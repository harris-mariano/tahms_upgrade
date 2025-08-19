require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdmin
  module Config
    module Actions
      class AccomplishmentStatistics < RailsAdmin::Config::Actions::Base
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
          'accomplishment_statistics'
        end

        register_instance_option :link_icon do
          'icon-eye-open'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            modify_from_to_params!
            branch_parameter_fix!
            find_errors

            params[:action_id] = SubCategory.joins(:main_category).where(main_categories: {en_name: DefaultProperties::MainCategories::WORK}).pluck(:id) if params[:action_id].blank?

            @fields = Admin::Fields::ACCOMPLISHMENT_STATISTICS.dup
            @abstract_object = Game
            @selected_actions = params[:action_id].map(&:to_s) rescue []
            @teams = UserTeam.all
            @totals = {summary_time: 0, count: 0, average_time: 0}
            @targets = if User.where(id: params[:user_id]).present?
              User.where(id: params[:user_id])
            else
              UserTeam.where(id: params[:team_id])
            end

            @users_list = User.all.each_with_object({}) do |user, users|
              if users.has_key?(key = user.user_team_id || 0)
                users[key] << [user.name, user.id]
              else
                users[key] = [[user.name, user.id]]
              end
            end

            @objects = get_accomplishment_data if @errors.empty?

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : 200), layout: !request.xhr?
              end
              format.js do
                render partial: 'statistics', locals: {remove_pagination: true}
              end
              format.csv do
                if @errors.empty?
                  stream = render_to_string(partial: @action.template_name.to_s)
                  stream.encode!(Encoding::Shift_JIS, {invalid: :replace, undef: :replace, :replace => "?"}) if current_user.locale == "ja"
                  send_data(stream, :type=>"text/csv",:filename => "#{@action.template_name}-#{Time.current.to_i}.csv")
                else
                  flash[:error] = @errors.join("\n")
                  redirect_to :back
                end
              end
            end
          end
        end
      end
    end
  end
end
