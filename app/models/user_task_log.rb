class UserTaskLog < ApplicationRecord
  include TimeScopable
  include Arelable
  include RailsAdminUserTaskLog

  has_paper_trail

  acts_as_paranoid

  belongs_to :user_work_log
  belongs_to :action, class_name: "SubCategory", foreign_key: "action_id"
  belongs_to :category, class_name: "MainCategory", foreign_key: "category_id"
  belongs_to :user
  belongs_to :added_by, class_name: 'User', foreign_key: 'added_by_id'
  belongs_to :updated_by, class_name: 'User', foreign_key: 'updated_by_id'
  belongs_to :sub_category, foreign_key: 'action_id'
  belongs_to :game
  has_one :user_team, through: :user
  has_one :branch, through: :user
  has_one :company, through: :game

  after_validation :work_ended?

  # VALIDATIONS START
  validates_presence_of :user, :category, :action, :task_start

  validates :action, presence: true, if: :has_ended?
  validates :count, :numericality => {:greater_than => 0, if: :has_ended?}, presence: {if: :has_ended?}
  validates :game, presence: true, if: :is_task_work_category?
  validates :user_work_log, presence: true

  validate :within_bounds_of_work
  validate :count_rule
  validate :category_and_action_should_match
  validate :category_and_game_should_match
  validate :user_consistent_with_work

  def within_bounds_of_work
    if user_work_log.present?
      errors.add(:task_end, I18n.t("messages.is_out_of_bounds")) if (user_work_log.work_end.present? && (task_end || user_work_log.work_end) > user_work_log.work_end rescue false)
      errors.add(:task_start, I18n.t("messages.is_out_of_bounds")) if (user_work_log.work_start.present? && task_start < user_work_log.work_start rescue false)
    end
  end

  def count_rule
    errors.add(:count, :invalid) if self.count != 1 && !self.is_task_work_category?
  end

  def category_and_action_should_match
    if action.present?
      errors.add(:action_id, I18n.t("messages.does_not_belong")) unless action.main_category_id == category_id
    end
  end

  def category_and_game_should_match
    unless category.blank?
      errors.add(:game_id, :present) if category.en_name != DefaultProperties::MainCategories::WORK && game_id.present?
    end
  end

  def user_consistent_with_work
    if user_work_log.present?
      errors.add(:user, I18n.t('messages.wrong_user_in_log')) if user_work_log.user != user
    end
  end

  private :within_bounds_of_work, :count_rule, :category_and_action_should_match, :category_and_game_should_match, :user_consistent_with_work
  # VALIDATIONS END

  after_initialize do
    self.count = 1 if self.new_record?
  end

  # Overriding user get method to fetch soft deleted user
  def user
    User.unscoped { super }
  end

  def work_ended?
    work_end_time = self.user_work_log.blank? ? nil : self.user_work_log.work_end

    if work_end_time
      if task_end.blank?
        if Time.current > work_end_time.in_time_zone
          errors.add(:task_log, I18n.t('messages.task_end_before_work_end'))
        end
      end
    end
  end

  def has_task_ended?
    self.task_end.present?
  end

  def does_not_has_task_ended?
    self.task_end.nil?
  end

  def is_task_work_category?
    MainCategory.where(id: self.category_id).pluck(:en_name).first == DefaultProperties::MainCategories::WORK
  end

  def duration
    if self.task_end
      self.task_end.to_i - self.task_start.to_i
    else
      Time.current.to_i - self.task_start.to_i
    end
  end

  def duration_within_parameters(time_range)
    if self.task_end.to_i < self.task_start.to_i
      return (0..1)
    end

    if self.task_end
      (self.task_start.to_i..self.task_end.to_i) & time_range
    else
      (self.task_start.to_i..Time.current.to_i) & time_range
    end
  end

  def current_activity
    return "#{sub_category.name}" unless game
    return "#{sub_category.name} for #{game.name}"
  end

  class << self

    def label_column(locale)
      "CONCAT('#{self.model_name.human}#', id)"
    end

    def work_invalidated(included = true)
      where_query = if included
        "#{UserTaskLog.table_name}.task_start < #{UserWorkLog.table_name}.work_start OR IFNULL(#{UserTaskLog.table_name}.task_end, CURRENT_TIMESTAMP) > IFNULL(#{UserWorkLog.table_name}.work_end, CURRENT_TIMESTAMP)"
      else
        "#{UserTaskLog.table_name}.task_start >= #{UserWorkLog.table_name}.work_start AND IFNULL(#{UserTaskLog.table_name}.task_end, CURRENT_TIMESTAMP) <= IFNULL(#{UserWorkLog.table_name}.work_end, CURRENT_TIMESTAMP)"
      end

      joins(:user_work_log).where(where_query)
    end

    def to_csv(options = {})
      CSV.generate(options) do |csv|
        csv << ["User", "User Team", "Category", "Action", "Game", "Comment", "Count", "Start Task", "End Task", "Duration"] #column_names
        all.each do |item|
          user = User.find(item.user_id)
          csv << [
            user.name,
            user.team_name,
            item.category.nil? ? " " : item.category.name,
            item.action.nil? ? " " : item.action.name,
            item.game.nil? ? " " : item.game.name,
            item.comment,
            item.count,
            item.task_start.strftime("%m/%d/%y %H:%M:%S"),
            item.task_end.strftime("%m/%d/%y %H:%M:%S"),
            item.time_diff,
          ]
          #item.attributes.values_at(*column_names)
        end
      end
    end
  end

  def self.check_exceeded_time_tasks
    if (time_limit = (Setting.auto_end_time || 10_800).to_i.seconds) > 0
      PaperTrail.whodunnit = Admin::CRON_USER_NAME
      UserTaskLog.where(task_end: nil).where("task_start <= ?", (Time.current - time_limit)).each do |task|
        task.task_end = task.task_start + time_limit
        task.save if task.valid?
      end
    end
  end
end
