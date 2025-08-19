module RailsAdmin
  module Config
    module Actions
      class WorkLogTSV < RailsAdmin::Config::Actions::Base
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
          'work_log_tsv'
        end

        register_instance_option :link_icon do
          'fa fa-download'
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :controller do
          Proc.new do
            @page_name = I18n.t('admin.actions.work_log_tsv.title')

            @year_filter_options = (UserTaskLog.order(task_start: :asc).first.task_start.to_date..Date.today).map(&:year).uniq
            params[:year] = Date.today.year unless params[:year].present?
            params[:month] = Date.today.month unless params[:month].present?

            if params[:submitted].present?
              date = Date.strptime("#{params[:month]}/#{params[:year]}", '%m/%Y')
              start_date = date.beginning_of_month.beginning_of_day
              end_date = date.end_of_month.end_of_day

              @work_logs_to_tsv = ActiveRecord::Base.connection.execute("
                SELECT 
                  DATE_FORMAT(CONVERT_TZ(user_task_logs.task_start, '+00:00', '+09:00'), '%Y%m' ) as year_and_month,
                  SUM(TIMESTAMPDIFF(SECOND,user_task_logs.task_start,user_task_logs.task_end)) as task_duration,
                  SUM(user_task_logs.count) as task_count,
                  users.employee_number as employee_number,
                  users.name as user_name,
                  branches.name as branch_name,
                  user_teams.name as team_name,
                  companies.name as company_name,
                  games.name as game_name,
                  main_categories.ja_name as main_category,
                  sub_categories.ja_name as sub_category,
                  companies.wbd_number as company_wbd_number,
                  games.oss_number as game_oss_number
                FROM
                  user_task_logs 
                  LEFT JOIN users ON users.id = user_task_logs.user_id
                  LEFT JOIN branches ON branches.id = users.branch_id
                  LEFT JOIN user_teams ON user_teams.id = users.user_team_id
                  LEFT JOIN games ON games.id = user_task_logs.game_id
                  LEFT JOIN companies ON companies.id = games.company_id
                  LEFT JOIN main_categories ON main_categories.id = user_task_logs.category_id
                  LEFT JOIN sub_categories ON sub_categories.id = user_task_logs.action_id
                WHERE
                  '#{start_date}' <= user_task_logs.task_start AND
                  user_task_logs.task_start <= '#{end_date}' AND
                  user_task_logs.deleted_at IS NULL
                GROUP BY users.employee_number, companies.wbd_number, games.oss_number, main_categories.ja_name, sub_categories.ja_name
              ")
            end

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : :ok)
              end
              format.csv do
                stream = render_to_string(partial: @action.template_name.to_s)
                stream.encode!(Encoding::Shift_JIS, {invalid: :replace, undef: :replace, :replace => "?"}) if current_user.locale == "ja"
                send_data(stream, :type=>"text/csv",:filename => "#{end_date.strftime("%Y-%m")}.tsv")
              end
            end
          end
        end
      end
    end
  end
end
