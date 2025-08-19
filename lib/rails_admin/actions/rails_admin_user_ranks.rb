require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminUserRanks
end

module RailsAdmin
  module Config
    module Actions
      class UserRanks < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :pjax? do
          false
        end

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'user_ranks'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            modify_from_to_params!
            branch_parameter_fix!
            find_errors
            params[:sort] = Admin::Sort::UserRank::TOTAL_WORK_TIME unless params[:sort].present? && Admin::Sort::UserRank::ALL_SORTS.include?(params[:sort])
            params[:show_no_data] = RadioScope::NO if params[:show_no_data].blank?

            @users = User.all

            if @errors.empty?
              params.permit!
              user_condition = {}

              user_condition[:user_team_id] = params[:user_team_id] unless params[:user_team_id].blank? || params[:user_team_id].to_s == "0"
              user_condition[:branch_id] = params[:branch_id] unless params[:branch_id].blank? || params[:branch_id].to_s == "0"

              @user_list = User.where(user_condition)
              from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
              to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
              conditions = params.slice(:game_id, :action_id).select{|key, value| value.present? && value.to_i > 0 rescue false }.merge({main_categories: {en_name: DefaultProperties::MainCategories::WORK}})
              options    = {add_summary: true, add_average: true, include_log_count: true}

              conditions[:users] = user_condition unless user_condition.empty?

              user_summary = UserTaskLog.joins(:user, :category).where(conditions).work_invalidated(false).summarize(from_time, to_time, :user_id, options)
              user_items   = Hash[user_summary.entries.map{|item| [item["user_id"], item]}]

              @items = @user_list.inject([]) do |result, user|
                target = (user_items[user.id] || {log_count: 0, summary_time: 0, summary_average_time: 0, no_data: true}).symbolize_keys

                result + [{user_id: user.id, user_name: user.name, total_count: target[:log_count], average_work_time: target[:summary_average_time].to_i, total_work_time: target[:summary_time].to_i, no_data: target[:no_data]}]
              end
              @items.delete_if { |item| item[:no_data] == true } if params[:show_no_data].to_s == RadioScope::NO.to_s
              @items.sort_by!{|object| object[params[:sort].to_sym]}

              params[:direction] = Sort::DESCENDING if params[:direction].blank? && params[:sort] != Admin::Sort::UserRank::AVERAGE_WORK_TIME
              @items.reverse! if params[:direction] != Sort::ASCENDING
            end

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : 200)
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

        register_instance_option :link_icon do
          'icon-list'
        end
      end
    end
  end
end
