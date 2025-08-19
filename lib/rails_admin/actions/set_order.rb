require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdmin
  module Config
    module Actions
      class SetOrder < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :collection do
          true
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :visible? do
          if bindings[:abstract_model].model.in?([SubCategory, Game])
            bindings[:controller].can_view?(bindings[:abstract_model].model)
          else
            false
          end
        end

        register_instance_option :route_fragment do
          'set_order'
        end

        register_instance_option :link_icon do
          'fa fa-bars'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            branch_parameter_fix!

            if request.post?
              target_model = params[:target] #SubCategory or Game
              arrangement  = params[:arrangement]
              branch_id    = params[:branch_id]
              team_id      = params[:user_team_id]

              group_type   = team_id.present? ? :user_team_id : :branch_id
              group_id     = team_id.present? ? team_id.presence : branch_id.presence

              arrangement  = arrangement.join(',') if arrangement.is_a? Array
              target_class = Object.const_get("#{target_model}") rescue nil

              if target_class
                target_class.set_order(group_id, group_type, arrangement.split(','))
                result = true
              else
                result = false
              end

              render json: {:success => result}
            else
              target_model       = @abstract_model.model_name.underscore
              setting            = Setting.find_by_key("#{target_model}_order")
              branch             = Branch.where(id: params[:branch_id]).first
              association        = @abstract_model.model_name == "Game" ? [:company, :user_teams] : :main_category
              team               = UserTeam.where(id: params[:user_team_id]).first if @abstract_model.model_name == "Game"

              if params[:clear] == "true"
                @abstract_model.model_name.constantize.clear_order params[:branch_id].presence
                redirect_to rails_admin.set_order_path(model_name: @abstract_model.model_name, params: params.except(:clear))
              else
                user_team_condition = {user_teams: {id: team.id}} if team
                @objects ||= @abstract_model.model_name.constantize.arranged(params[:branch_id].presence, params[:user_team_id].presence).where(user_team_condition.presence).includes(association)
              end
            end
          end
        end
      end
    end
  end
end
