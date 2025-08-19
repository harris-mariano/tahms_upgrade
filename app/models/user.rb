require 'ostruct'

class User < ApplicationRecord
  include RailsAdminUser

  devise :database_authenticatable, :rememberable, :trackable

  acts_as_paranoid

  validates_uniqueness_of :name, :user_id
  validates_presence_of :name, :user_team, :user_id, :branch, :timezone, :locale
  validates_confirmation_of :password
  validates_length_of :password, minimum: 8, if: :encrypted_password_changed?
  validates_length_of :employee_number, maximum: 7, message: proc { I18n.t('messages.employee_number_too_long') }
  validates_presence_of :password_confirmation, if: :encrypted_password_changed?
  validates_presence_of :password, on: :create
  validates_inclusion_of :timezone, :in => Timezone::SELECTED_TIMEZONE.keys, allow_nil: true
  validates_inclusion_of :locale, in: Locale::ALLOWABLE_LOCALES.map(&:to_s)
  validates_uniqueness_of :employee_number, allow_blank: true, allow_nil: true

  validate :check_if_user_exists_with_deleted_records

  before_validation :strip_whitespace
  # before_save :encrypt_password

  has_many :user_task_logs
  has_many :user_work_logs
  belongs_to :user_team
  belongs_to :branch
  belongs_to :user_group
  before_destroy :check_if_user_permanent

  SettingChangeable = [:timezone, :locale]

  def team_name
    self.user_team_id ? self.user_team.name : " "
  end

  def self.authenticate(login_name, password)
    user = User.find_by_user_id(login_name)
    if user && user.password_hash.present? && user.password_hash == BCrypt::Engine.hash_secret(password, user.password_salt)
      user
    else
      nil
    end
  end

  def current_work_log
    @work_log ||= self.user_work_logs.where(work_end: nil).first
    @work_log
  end

  def current_task_log
    if self.current_work_log
      self.current_work_log.user_task_logs.where(task_end: nil).last
    else
      nil
    end
  end

  def timezone_enum
    Timezone::SELECTED_TIMEZONE.map{|name, zone| [zone.to_s, name]}
  end

  def locale_enum
    [[I18n.t("labels.en"), Locale::ENGLISH], [I18n.t("labels.ja"), Locale::JAPANESE]]
  end

  def update_one_attribute!(attribute, value)
    User.valid_attribute?(attribute, value) ? self.update_attribute(attribute, value) : false
  end

  def self.valid_attribute?(attribute, value)
    mock = self.new(attribute => value)
    mock.valid?

    mock.errors[attribute].blank?
  end

  def email_required?
    false
  end

  def email_changed?
    false
  end

  def check_if_user_permanent
    raise Exceptions::UserPermanentException.new('Cannot Delete User') if self.is_permanent?
  end

  def strip_whitespace
    self.user_id = self.user_id.strip if self.user_id.present?
  end

  def self.current
    Thread.current[:user]
  end

  def self.current=(user)
    Thread.current[:user] = user
  end

  def check_if_user_exists_with_deleted_records
    errors.add(:user_id, I18n.t('messages.similar_record_found')) unless User.only_deleted.where(user_id: self.user_id).count.zero?
  end

  def self.find_for_database_authentication(warden_conditions)
    conditions = warden_conditions.dup
    if conditions.has_key?(:user_id)
      where(conditions.to_hash).where(["BINARY(user_id) = :value", { :value => conditions[:user_id] }]).first
    end
  end

  def self.delete_expired_sessions
    ActiveRecord::SessionStore::Session.delete_all(["updated_at < ?", 24.hours.ago])
  end

  def self.currently_working_users(conditions)
    users_all = User.includes(:user_team).where(conditions).collect do |user|
      forced_ended_work_log = user.user_work_logs.select(:id, :forced_end).last
      {
        id: user.id,
        user_team: user.try(:user_team).try(:name),
        user_team_id: user.user_team_id,
        name: user.name,
        user_task_logs_id: nil,
        user_task_logs_task_start: nil,
        user_task_logs_task_end: nil,
        user_task_logs_comment: nil,
        user_work_logs_id: nil,
        user_work_logs_work_start: nil,
        user_work_logs_work_end: nil,
        user_work_logs_forced_end: forced_ended_work_log.try(:forced_end?),
        user_work_logs_forced_end_id: forced_ended_work_log.try(:id),
        sub_categories_name: nil,
        games_name: nil
      }
    end

    UserTaskLog.includes(:user, :user_work_log, :action, :game).where(users: conditions).where(task_end: nil).order(:user_id).each do |task_log|
      work_log = task_log.user_work_log

      target = users_all.index{|x| x[:id] == task_log.user_id}
      users_all[target] = users_all[target].merge(
        {
          user_task_logs_id: task_log.id,
          user_task_logs_task_start: task_log.task_start,
          user_task_logs_task_end: task_log.task_end,
          user_task_logs_comment: task_log.comment,
          user_work_logs_id: work_log.id,
          user_work_logs_work_start: work_log.work_start,
          user_work_logs_work_end: work_log.work_end,
          sub_categories_name: task_log.try(:action).try(:name),
          games_name: task_log.try(:game).try(:name)
        }
      )
    end

    UserWorkLog.includes(:user).where(users: conditions).where(work_end: nil).order(:user_id).each do |work_log|
      target = users_all.index{|x| x[:id] == work_log.user_id}
      users_all[target] = users_all[target].merge(
        {
          user_work_logs_id: work_log.id,
          user_work_logs_work_start: work_log.work_start,
          user_work_logs_work_end: work_log.work_end
        }
      )
    end

    users_all.map{ |obj| OpenStruct.new(obj) }
  end

  def self.user_today_status_calculations(user, work_target, task_log_info, categories)
    item_data   = {name: user.name, id: user.id}
    task_target = task_log_info[user.id] || {}
    by_category = Hash[task_target.map{|user| [user["category_id"], user]}]
    work_time   = 0

    categories.each do |category|
      item_data["#{category.name.downcase}_time".to_sym] = (by_category[category.id] || {})["summary_time"].to_i
      item_data["#{category.name.downcase}_percent".to_sym] = (((by_category[category.id] || {})["summary_time"].to_i) / work_target["summary_time"].to_f) * 100
      work_time += item_data["#{category.name.downcase}_time".to_sym]
    end

    blank_time = (work_target["summary_time"] - work_time)
    blank_percent = (blank_time/work_target["summary_time"].to_f) * 100

    item_data.merge!(blank_time: blank_time, blank_percent: blank_percent, no_data: work_target["no_data"]).each do |key, value|
      item_data[key] = 0 if value.is_a?(Numeric) && (value < 0 || (value.is_a?(Float) && value.nan?))
    end

    item_data
  end
end
