Kaminari.configure do |config|
  config.page_method_name = :per_page_kaminari
end


if defined?(WillPaginate)
  module WillPaginate
    module ActiveRecord
      module RelationMethods
        def per(value = nil)
          per_page(value)
        end

        def total_count(column_name = nil, options = {})
          count(column_name, options)
        end

        def total_int_count(column_name = nil, options = {})
          c = count(column_name, options)
          if c.is_a?(Hash) || c.is_a?(ActiveSupport::OrderedHash)
            c.count
          else
            c
          end
        end
      end
    end

    module CollectionMethods
      alias_method :num_pages, :total_pages
    end
  end
end