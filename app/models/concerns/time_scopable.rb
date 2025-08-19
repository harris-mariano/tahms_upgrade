module TimeScopable
  extend ActiveSupport::Concern
  include Arelable

  included do
    scope :with_start_time, ->(datetime) { where(self.start_field => datetime..(self.last_task_start || Time.current).end_of_day) }
    scope :with_end_time, ->(datetime) { where(self.end_field => (self.first_task_end || Time.current).beginning_of_day..datetime) }

    validate :end_time_greater_than_start
    validate :only_one_log_active
    validate :should_not_overlap
  end

  class_methods do
    def last_task_start
      UserTaskLog.select(:task_start).where.not(task_start: nil).order("task_start ASC").last.task_start rescue nil
    end

    def first_task_end
      UserTaskLog.select(:task_end).where.not(task_end: nil).order("task_end ASC").first.task_end rescue nil
    end

    def start_field
      "#{self.name[/\User(.*?)Log/,1].downcase}_start".to_sym
    end

    def end_field
      "#{self.name[/\User(.*?)Log/,1].downcase}_end".to_sym
    end

    def between_condition(from, to)
      from_to(start_field, end_field, from, to)
    end

    def where_in_between(from, to)
      where(between_condition(from, to))
    end

    def from_and_to_day_summary(from, to, options = {})
      options[:grouping] = options[:grouping].is_a?(Array) ? options[:grouping] : [options[:grouping]].compact

      fields = {}
      fields[:include_all] = true if options[:include_all]
      fields[:include_count] = {alias_name: "record_count"} if options[:include_count]
      fields[:include_log_count] = {alias_name: "log_count"} if options[:include_log_count]
      fields[:add_summary] = {from: from, to: to, alias_name: "summary_time"} if options[:add_summary]
      fields[:add_average] = {from: from, to: to, alias_name: "summary_average_time", count: options[:count]} if options[:add_average]
      fields[:add_duration] = {from: from, to: to, alias_name: "time_duration"} if options[:add_duration]
      fields[:time_difference_average] = {from: from, to: to, alias_name: "time_duration_average"} if options[:time_difference_average]

      select(options[:grouping]).with_timescoped_fields(fields).where_in_between(from, to).group(options[:grouping])
    end

    def with_timescoped_fields(fields = {})
      selectables = []

      fields.each do |key, options|
        case key
        when :include_all
          selectables << Arel.star
        when :include_count
          selectables << self_id_count_arel(alias_name: options[:alias_name])
        when :include_log_count
          selectables << log_count_arel(alias_name: options[:alias_name])
        when :add_summary
          selectables << summary_time_arel(options.slice(:from, :to, :alias_name))
        when :add_summary_average
          selectables << summary_average_time_arel(options.slice(:from, :to, :alias_name))
        when :add_average
          selectables << average_time_arel(options.slice(:from, :to, :alias_name, :count))
        when :add_duration
          selectables << duration_arel(options.slice(:from, :to, :alias_name))
        when :time_difference_average
          selectables << duration_average_arel(options.slice(:from, :to, :alias_name))
        end
      end

      select(selectables)
    end

    # TODO: Precision check
    def average_time_of_date(date, alias_name = nil)
      date_format = "%m/%d/%Y"
      target_date = date.strftime(date_format)

      start   = Time.zone.local_to_utc(Time.strptime(target_date, date_format).beginning_of_day)
      ending  = Time.zone.local_to_utc(Time.strptime(target_date, date_format).end_of_day)

      select(average_time_arel(from: start, to: ending, alias_name: alias_name)).start_to_end_scope(target_date, target_date)
    end

    def start_to_end_scope(start_date_string, end_date_string)
      start_datetime  = start_date_string.blank? ? nil : Time.zone.local_to_utc(Time.strptime(start_date_string, "%m/%d/%Y").beginning_of_day)
      end_datetime    = end_date_string.blank? ? nil : Time.zone.local_to_utc(Time.strptime(end_date_string, "%m/%d/%Y").end_of_day)

      if start_datetime && end_datetime
        where_in_between(start_datetime, end_datetime)
      elsif start_datetime && end_datetime.nil?
        with_start_time(start_datetime)
      elsif start_datetime.nil? && end_datetime
        with_end_time(end_datetime)
      else
        all
      end
    end

    def in_between(from, to, date_format = "%m/%d/%Y")
      return self if from.blank? && to.blank?

      from_date = Time.zone.local_to_utc((Time.strptime(from, date_format) rescue Time.current)).beginning_of_day
      to_date   = Time.zone.local_to_utc((Time.strptime(to, date_format) rescue Time.current)).end_of_day

      where("#{self.table_name}.#{start_field} >= ?", from_date).where("#{self.table_name}.#{end_field} <= ?", to_date)
    end

    def summarize(from, to, grouping = [], options = {})
      grouping    = [grouping].compact unless grouping.is_a? Array
      connection  = ActiveRecord::Base.connection
      group_by    = []
      scope       = without_invalid_data

      assocs = []

      grouping.each do |group|
        if group.is_a? Symbol
          if column_names.map(&:to_sym).include?(group)
            group_by << "#{self.table_name}.#{group}"
          else
            if reflection = reflect_on_association(group)
              group_by << reflection.foreign_key
            end
          end
        elsif group.is_a? Hash
          group.each do |key, value|
            if reflection = reflect_on_association(key)
              if reflection.klass.column_names.map(&:to_sym).include?(value)
                group_by << "#{reflection.table_name}.#{value.to_s}"
                assocs << key
              end
            end
          end
        end
      end

      options[:grouping] = group_by unless group_by.blank?

      connection.select_all scope.joins(assocs).from_and_to_day_summary(from, to, options.slice(:add_summary, :add_average, :include_count, :include_log_count, :grouping, :count)).to_sql
    end

    def without_invalid_data
      starting = time_attribute_as_arel(start_field, nil, allow_null: false)
      ending   = time_attribute_as_arel(end_field, nil, allow_null: false)

      where.not(starting.gt(ending))
    end

    def task_start_in_date(date)
      datetime = Time.zone.local_to_utc(date.to_date.to_time)

      where("#{self.table_name}.#{start_field} >= ?", datetime.beginning_of_day)
    end

    def task_end_in_date(date)
      datetime = Time.zone.local_to_utc(date.to_date.to_time)

      where("#{self.table_name}.#{end_field} <= ?", datetime.end_of_day)
    end

    def ransackable_scopes(auth_object = nil)
      [:task_start_in_date, :task_end_in_date]
    end
  end

  def time_diff
    time_diff = raw_time_diff

    hrs = time_diff / 3600
    time_diff -= hrs * 3600

    mins = time_diff / 60
    time_diff -= mins * 60

    secs = time_diff

    "#{hrs.to_s.rjust(2,'0')}:#{mins.to_s.rjust(2,'0')}:#{secs.to_s.rjust(2,'0')}"
  end

  def time_diff_average
    time_diff = raw_time_diff / count

    hrs = time_diff / 3600
    time_diff -= hrs * 3600

    mins = time_diff / 60
    time_diff -= mins * 60

    secs = time_diff

    "#{hrs.to_s.rjust(2,'0')}:#{mins.to_s.rjust(2,'0')}:#{secs.to_s.rjust(2,'0')}"
  end

  def raw_time_diff
    ((self.send(self.class.end_field) || Time.current) - (self.send(self.class.start_field) || Time.current)).to_i
  end

  def overlapping_records
    self.class.where(user_id: user_id).where.not(id: id).where(":new_start <= #{self.class.end_field} AND :new_end >= #{self.class.start_field}", new_start: (start_time || Time.current), new_end: (end_time || Time.current))
  end

  def has_ended?
    start_time.present? && end_time.present?
  end

  def save(*args)
    super(*args)
  rescue ActiveRecord::StatementInvalid => e
    error_from_state(e)
  end

  def error_from_state(error)
    original = error.original_exception

    if original.is_a?(Mysql2::Error)
      state = original.sql_state.to_i rescue 0

      case state
      when SQLStates::END_TIME_BEHIND
        errors.add(self.class.end_field, I18n.t("errors.messages.greater_than", count: self.class.human_attribute_name(self.class.start_field)))
      when SQLStates::LOG_ALREADY_STARTED
        errors.add(:id, I18n.t("messages.#{self.is_a?(UserTaskLog) ? 'task_not_yet_ended' : 'work_not_ended'}"))
      when SQLStates::OVERLAPPING_RECORDS
        errors.add(target_field, "#{I18n.t("errors.messages.invalid")}! #{I18n.t("messages.time_overlaps")}")
      when SQLStates::TASK_STILL_PROGRESS
         errors.add(self.class.end_field, "#{I18n.t('labels.error')}: #{I18n.t('messages.task_not_yet_ended')}")
      when SQLStates::TASK_START_OUT
        errors.add(self.class.start_field, I18n.t("messages.is_out_of_bounds"))
      when SQLStates::TASK_END_OUT
        errors.add(self.class.end_field, I18n.t("messages.is_out_of_bounds"))
      else
        raise error
      end
    else
      raise error
    end
  end

  private
  def start_time
    self.send(self.class.start_field)
  end

  def end_time
    self.send(self.class.end_field)
  end

  def target_field
    self.new_record? ? self.class.start_field : self.class.end_field
  end

  # START VALIDATIONS
  def end_time_greater_than_start
    errors.add(self.class.end_field, I18n.t("errors.messages.greater_than", count: self.class.human_attribute_name(self.class.start_field))) if end_time.present? && start_time.present? && end_time < start_time
  end

  def only_one_log_active
    if start_time.present? && end_time.nil?
      errors.add(:id, I18n.t("messages.#{self.is_a?(UserTaskLog) ? 'task_not_yet_ended' : 'work_not_ended'}")) unless (self.class.where(user_id: self.user_id, self.class.end_field => nil).where.not(self.class.start_field => nil).pluck(:id) - [self.id]).count.zero?
    end
  end

  def should_not_overlap
    errors.add(target_field, "#{I18n.t("errors.messages.invalid")}! #{I18n.t("messages.time_overlaps")}") unless overlapping_records.count.zero?
  end
  # END VALIDATIONS
end
