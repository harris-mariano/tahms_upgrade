require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdmin
  module Config
    module Actions
      class WorkLogsRatio < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'work_logs_ratio'
        end

        register_instance_option :link_icon do
          'fa fa-download'
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :controller do
          Proc.new do
            @page_name = I18n.t('admin.actions.work_logs_ratio.title')

            @year_filter_options = (UserTaskLog.order(task_start: :asc).first.task_start.to_date..Date.today).map(&:year).uniq
            params[:year] = Date.today.year unless params[:year].present?
            params[:month] = Date.today.month unless params[:month].present?

            if params[:submitted].present?
              date = Date.strptime("#{params[:month]}/#{params[:year]}", '%m/%Y')
              start_date = date.beginning_of_month.beginning_of_day
              end_date = date.end_of_month.end_of_day

              @user_task_logs = UserTaskLog.where.not(game: nil).where("task_start BETWEEN ? AND ?", start_date, end_date)
              @users = User.includes(:branch, :user_team).with_deleted
              @games = Game.includes(:company).all
              @time_sums = @user_task_logs.group(:user_id, :game_id).sum("TIMESTAMPDIFF(SECOND, task_start, task_end)")
              @user_time_sums = @user_task_logs.group(:user_id).sum("TIMESTAMPDIFF(SECOND, task_start, task_end)")
            end

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : :ok)
              end
              format.csv do
                stream = render_to_string(partial: @action.template_name.to_s)
                stream.encode!(Encoding::Shift_JIS, {invalid: :replace, undef: :replace, :replace => "?"}) if current_user.locale == "ja"
                send_data(stream, :type=>"text/csv",:filename => "#{end_date.strftime("%Y-%m")}.csv")
              end
            end
          end
        end
      end
    end
  end
end

