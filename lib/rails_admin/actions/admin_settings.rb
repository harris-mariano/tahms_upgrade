require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

require_dependency 'math_utilities'

module RailsAdminSettings
end

include MathUtil
module RailsAdmin
  module Config
    module Actions
      class AdminSettings < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'settings'
        end

        register_instance_option :link_icon do
          'fa fa-cog'
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :controller do
          Proc.new do
            auto_end_setting = Setting.find_or_create_by(key: :auto_end_time) do |setting|
              setting.value  = Setting::SETTINGS[:auto_end_time][:default_value]
            end

            user_group_edit_time = Setting.find_or_create_by(key: :edit_time_lock) do |setting|
              setting.value      = Setting::SETTINGS[:edit_time_lock][:default_value]
            end

            if can_edit?(:admin_settings)
              hours = params[:auto_end_hours].try(:to_i)
              minutes = params[:auto_end_minutes].try(:to_i)
              if hours && minutes
                total_seconds = (hours.hours + minutes.minutes).to_i
              end

              auto_end_setting.update_attributes(value: total_seconds) if total_seconds
            end
          end
        end
      end
    end
  end
end
