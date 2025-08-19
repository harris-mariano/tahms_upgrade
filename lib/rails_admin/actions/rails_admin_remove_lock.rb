require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminRemoveLock
end

module RailsAdmin
  module Config
    module Actions
      class RemoveLock < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :member do
          true
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :http_methods do
          [:post]
        end

        register_instance_option :controller do
          Proc.new do
            begin
              unlock_resource!
            rescue
              # nothing to do here
            end

            respond_to do |format|
              format.html { redirect_to index_path(model_name: params[:model_name]) }
              format.js { render json: {} }
              format.json { render json: {} }
            end
          end
        end
      end
    end
  end
end
