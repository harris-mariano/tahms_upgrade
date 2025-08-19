require 'rails_admin/adapters/active_record'

module RailsAdmin
  module Adapters
    module ActiveRecord
      class StatementBuilder
        protected
        def unary_operators
          addition = get_assoc_ids_if_habtm || @column
          {
            '_blank' => ["(#{addition} IS NULL OR #{addition} = '')"],
            '_present' => ["(#{addition} IS NOT NULL AND #{addition} != '')"],
            '_null' => ["(#{addition} IS NULL)"],
            '_not_null' => ["(#{addition} IS NOT NULL)"],
            '_empty' => ["(#{addition} = '')"],
            '_not_empty' => ["(#{addition} != '')"],
          }
        end

        private
        def build_statement_for_enum
          return if @value.blank?

          if query = get_assoc_ids_if_habtm
            ["(? IN (#{query}))", Array.wrap(@value)]
          else
            ["(#{@column} IN (?))", Array.wrap(@value)]
          end
        end

        def get_assoc_ids_if_habtm
          columns = @column.split(".")

          if columns.length > 1
            klass_name, field = columns
            klass = klass_name.classify.constantize
            reflection = klass.reflect_on_association(field.to_sym)

            if reflection && reflection.macro == :has_and_belongs_to_many
              "(SELECT #{reflection.association_foreign_key} FROM #{reflection.join_table} WHERE #{reflection.foreign_key} = #{klass.table_name}.id)"
            end
          end
        rescue
          nil
        end
      end
    end
  end
end

# RailsAdmin::Adapters::ActiveRecord::StatementBuilder.include CustomExtensions::RailsAdminAdapters::ActiveRecord