module TaskTimerPatch
  module PaperTrailVersionConcern
    extend ::ActiveSupport::Concern

    module ClassMethods
      def where_object_changes_regex(args = {})
        raise ArgumentError, "expected to receive a Hash" unless args.is_a?(Hash)

        if columns_hash["object_changes"].type == :jsonb
          args.each { |field, value| args[field] = [value] }
          where("object_changes @> ?", args.to_json)
        elsif columns_hash["object"].type == :json
          predicates = []
          values = []
          args.each do |field, value|
            predicates.push(
              "((object_changes->>? ILIKE ?) OR (object_changes->>? ILIKE ?))"
            )
            values.concat([field, "[#{value.to_json},%", field, "[%,#{value.to_json}]%"])
          end
          sql = predicates.join(" and ")
          where(sql, *values)
        else
          arel_field = arel_table[:object_changes]
          where_conditions = args.map { |field, value|
            where_object_changes_condition_regex(arel_field, field, value)
          }
          where_conditions = where_conditions.reduce { |a, e| a.and(e) }
          where(where_conditions)
        end
      end

      def where_object_changes_condition_regex(arel_field, field, value)
        m1 = nil
        m2 = nil

        predicate = "[^\n\r]*" unless field.to_s.ends_with?("_id") || field.to_s == "id"

        case PaperTrail.serializer.yaml_engine_id
        when :psych
          m1 = "#{arel_field.name} REGEXP '\n#{field}:\n- #{predicate}#{value}'"
          m2 = "#{arel_field.name} REGEXP '\n#{field}:\n- [^\n\r]*\n- #{predicate}#{value}'"
        when :syck
          m1 = "#{arel_field.name} REGEXP '\n#{field}: \n- #{predicate}#{value}'"
          m2 = "#{arel_field.name} REGEXP '\n#{field}: \n- [^\n\r]*\n- #{predicate}#{value}'"
        else
          raise "Unknown yaml engine"
        end

        Arel::Nodes::NamedFunction.new("", [Arel::Nodes::SqlLiteral.new(m1)]).or(Arel::Nodes::NamedFunction.new("", [Arel::Nodes::SqlLiteral.new(m2)]))
      end
    end
  end
end