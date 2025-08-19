class UserWorkLog < ApplicationRecord
  include TimeScopable
  include Arelable
  include RailsAdminUserWorkLog

  has_paper_trail

  belongs_to :user
  belongs_to :added_by, class_name: 'User', foreign_key: 'added_by_id'
  belongs_to :updated_by, class_name: 'User', foreign_key: 'updated_by_id'
  has_many :user_task_logs
  has_one :user_team, through: :user
  has_one :branch, through: :user

  after_validation :compare_work_end_to_task_end, :compare_work_start_to_task_start
  before_update :work_end_present?

  # VALIDATIONS START
  validates :work_start, presence: true
  validates :user, presence: true
  validate :no_active_task_log

  def no_active_task_log
    if work_end.present?
      errors.add(:work_end, "#{I18n.t('labels.error')}: #{I18n.t('messages.task_not_yet_ended')}") unless user_task_logs.where(task_end: nil).count.zero?
    end
  end

  private :no_active_task_log
  # VALIDATIONS END

  # Overriding user get method to fetch soft deleted user
  def user
    User.unscoped { super }
  end

  def current_activity
    if user_task_logs.blank?
      return '-'
    else
      return user_task_logs.last.current_activity
    end
  end

  def duration
    if self.work_end
      self.work_end.to_i - self.work_start.to_i
    else
      Time.current.to_i - self.work_start.to_i
    end
  end

  def self.existing_work_log(user_id)
    worklog = UserWorkLog.where(user_id: user_id, work_end: nil).first
    if worklog
      worklog.id
    else
      nil
    end
  end

  def self.summary_select(summarize = false, from = nil, to = nil)
    from_date = from ? (Time.strptime(from, date_format) rescue Time.current).in_time_zone.beginning_of_day : nil
    to_date   = to ? (Time.strptime(to, date_format) rescue Time.current).in_time_zone.end_of_day : nil

    select_array = [
      summary_time_arel(from: from_date, to: to_date, alias_name: "summary_time"),
      self_id_count_arel(alias_name: "work_log_count"),
      average_time_arel(from: from_date, to: to_date, alias_name: "average_time")
    ]

    result = select(select_array)

    if summarize
      {
          summary_time: result.first.summary_time,
        work_log_count: result.first.work_log_count,
          average_time: result.first.average_time
      }
    else
      result
    end
  end

  def self.label_column(locale)
    "CONCAT('#{self.model_name.human}#', id)"
  end

  def self.check_for_forced_end 
    PaperTrail.whodunnit = Admin::CRON_USER_NAME

    UserWorkLog.where(work_end: nil)
               .where("work_start <= ?", 8.hours.ago)
               .each do |work_log|
      
      eight_hour_mark = work_log.work_start + 8.hours
      last_task       = work_log.user_task_logs.last 
      forced_end      = false 

      if last_task.nil? || last_task.task_end.present? 
        target_time = (last_task.nil? || last_task.task_end < eight_hour_mark) ? eight_hour_mark : last_task.task_end
      elsif last_task.task_end.blank? # HAS CURRENT TASK
        target_time = (last_task.task_start < eight_hour_mark) ? eight_hour_mark : last_task.task_start
      end

      forced_end = true if (Time.current - target_time) > 3.hours

      if last_task && last_task.task_end.blank? 
        last_task.task_end = Time.current
        last_task.task_end.save if last_task.valid?
      end

      if forced_end 
        work_log.work_end   = Time.current
        work_log.forced_end = forced_end
        work_log.save if work_log.valid?
      end
    end
  end

  private

  def work_end_present?
    if work_end.blank?
      errors.add(:work_end, I18n.t('messages.work_end_required'))
      return false
    end
  end

  def last_task_log_end_time
    latest_task_log = self.user_task_logs.order(:task_end).last
    if latest_task_log
      if work_end < latest_task_log.task_end
        errors.add(:work_end, I18n.t('messages.task_has_been_ended_after_time'))
      end
    end
  end

  def compare_work_start_to_task_start
    first_task_log = self.user_task_logs.order(:task_end).first
    if first_task_log
      if work_start.in_time_zone > first_task_log.task_start.in_time_zone
        errors.add(:work_start, I18n.t('messages.work_start_less_task_start'))
        return false
        # errors.add(:work_start, "must be less than your first Task Start which is #{self.user_task_logs.first.task_start.to_time.strftime('%Y-%m-%d %H:%M:%S')}")
      end
    end
  end

  def compare_work_end_to_task_end
    latest_task_log = self.user_task_logs.order(:task_end).last
    if latest_task_log
      unless work_end.blank?
        if work_end.in_time_zone < latest_task_log.task_end.in_time_zone
          errors.add(:work_end, I18n.t('messages.work_end_greater_task_end', {task_end: latest_task_log.task_end.strftime('%Y-%m-%d %H:%M:%S')}))
          return false
        end
      end
    end
  end
end
