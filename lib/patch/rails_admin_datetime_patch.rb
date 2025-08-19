require 'rails_admin/config/fields/base'
require 'rails_admin/i18n_support'

module RailsAdmin
  module Config
    module Fields
      module Types
        class Datetime < RailsAdmin::Config::Fields::Base

          def localized_time_format
            meridian_indicator? ? '%I:%M:%S %p' : '%H:%M:%S'
          end

        end
      end
    end
  end
end
