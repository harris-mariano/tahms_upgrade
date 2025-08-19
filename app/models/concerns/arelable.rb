module Arelable
  extend ActiveSupport::Concern

  # TODO: make query friendly across databases
  class_methods do
    def aggregated_attribute_arel(attribute, condition = :gt, options = {})
      attr_arel = Arel::Nodes::NamedFunction.new "IFNULL", [arel_table[attribute], Arel::Nodes::Quoted.new(options[:time])]
      condition = attr_arel.send(condition, options[:time])

      Arel::Nodes::NamedFunction.new("IF", [condition, Arel::Nodes::Quoted.new(options[:time]), attr_arel], options[:alias_name])
    end

    def time_attribute_as_arel(attribute, condition = :gt, options = {})
      if(options[:allow_null])
        arel_table[attribute]
      else
        Arel::Nodes::NamedFunction.new "IFNULL", [arel_table[attribute], Arel::Nodes::Quoted.new(Time.current)], options[:alias_name]
      end
    end

    def duration_arel(options = {})
      work_start_arel = self.time_attribute_as_arel start_field, :lt, time: options[:from], allow_null: false
      work_end_arel   = self.time_attribute_as_arel end_field, :gt, time: options[:to], allow_null: false
      seconds_literal = Arel::Nodes::SqlLiteral.new options[:unit].blank? ? "SECOND" : options[:unit]

      Arel::Nodes::NamedFunction.new "TIMESTAMPDIFF", [seconds_literal, work_start_arel, work_end_arel], options[:alias_name]
    end

    def duration_average_arel(options = {})
      duration = duration_arel(from: options[:from], to: options[:to], unit: options[:unit])

      return duration unless self.column_names.include?("count")

      division = Arel::Nodes::Division.new duration, self.arel_table[:count]

      Arel::Nodes::NamedFunction.new "", [division], options[:alias_name]
    end

    def summary_time_arel(options = {})
      start_end_diff  = duration_arel from: options[:from], to: options[:to]

      Arel::Nodes::NamedFunction.new "SUM", [start_end_diff], options[:alias_name]
    end

    def summary_average_time_arel(options = {})
      start_end_diff  = duration_average_arel from: options[:from], to: options[:to]

      Arel::Nodes::NamedFunction.new "SUM", [start_end_diff], options[:alias_name]
    end

    def average_time_arel(options = {})
      summary_time    = summary_time_arel from: options[:from], to: options[:to]
      table_id_count  = column_names.include?("count") && options[:count].blank? ? log_count_arel(options.except(:alias_name)) : self_id_count_arel(options.except(:alias_name))

      division = Arel::Nodes::Division.new summary_time, table_id_count

      Arel::Nodes::NamedFunction.new "", [division], options[:alias_name]
    end

    def self_id_count_arel(options = {})
      attribute_aquired = if options[:count]
        begin
          options[:count].count
        rescue
          count_value = Arel::Nodes::Quoted.new(options[:count].nil? ? "#{table_name}.id" : options[:count])

          Arel::Nodes::NamedFunction.new "#{options[:count].nil? ? 'COUNT' : ''}", [count_value]
        end
      else
        arel_table[:id].count
      end

      attribute_aquired.as(options[:alias_name]) if options[:alias_name].present?

      attribute_aquired
    end

    def log_count_arel(options = {})
      attribute_aquired = arel_table[:count].sum
      attribute_aquired.as(options[:alias_name]) if options[:alias_name].present?

      attribute_aquired
    end

    def from_to(from_attribute, to_attribute, from_value, to_value)
      current_time = Time.current

      starting = time_attribute_as_arel(from_attribute, nil, allow_null: false)
      ending   = time_attribute_as_arel(to_attribute, nil, allow_null: false)

      starting.gteq(from_value).and(ending.lteq(to_value))
    end
  end
end