module RailsAdmin
  module Config
    module Actions
      class HistoryIndex < Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :authorization_key do
          :history
        end

        register_instance_option :collection do
          true
        end

        register_instance_option :http_methods do
          [:get, :put] # NEW / ROLLBACK
        end

        register_instance_option :route_fragment do
          'history'
        end

        register_instance_option :controller do
          proc do
            @general = true
            history_action
          end
        end

        register_instance_option :template_name do
          :history
        end

        register_instance_option :link_icon do
          'icon-book'
        end

        register_class_option :restrict_branch? do
          false
        end

        register_class_option :permission_key do
          nil
        end

        register_class_option :permission_category do
          Permission::MODEL_CATEGORY
        end
      end
    end
  end
end
