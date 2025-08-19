module UserLogging
  extend ActiveSupport::Concern

  included do
    helper_method :current_work_log
    helper_method :current_task_log
    helper_method :get_average_times
    helper_method :todays_task_logs
  end

  private

  def x_endwork
    current_user.user_work_logs.where(work_end: (Date.today.in_time_zone.beginning_of_day..Date.today.in_time_zone.end_of_day)).count
  end

  def current_work_log
    current_user.user_work_logs.where(work_end: nil).last || current_user.user_work_logs.build
  end

  def current_task_log
    current_user.user_task_logs.where(user_work_log_id: current_work_log.id, task_end: nil).last || current_user.user_task_logs.build(user_work_log_id: current_work_log.id)
  end

  def todays_task_logs
    target_date = Date.today.strftime("%m/%d/%Y")

    current_user.user_task_logs.includes(:game, :action).where.not(task_end: nil).start_to_end_scope(target_date, target_date).order("task_end DESC")
  end

  def get_average_times(user)
    base = UserTaskLog
            .where("category_id IN (SELECT id FROM main_categories WHERE en_name = '#{DefaultProperties::MainCategories::WORK}')")
            .where("created_at > ?", (Time.zone.now - 1.day).beginning_of_day)
                  
    user_flow = user.user_team_id.nil? ? ["user_id = ?", user.id] : ["user_id IN (SELECT id from users WHERE user_team_id = ?)", user.user_team_id]

    yesterday_team = base.average_time_of_date(Time.zone.yesterday).where(user_flow)
    yesterday_user = base.average_time_of_date(Time.zone.yesterday).where(user_id: user.id)
    today_user     = base.average_time_of_date(Time.current).where(user_id: user.id)

    connection = ActiveRecord::Base.connection
    get_time   = lambda { |x| connection.select_all("SELECT IFNULL((#{x.to_sql}), 0)")[0].values[0] rescue 0 }

    result = {
      "yesterday_team_average" => get_time.call(yesterday_team),
      "yesterday_user_average" => get_time.call(yesterday_user),
      "today_user_average"     => get_time.call(today_user)
    }

    result.inject({}){|results, item| results.merge item[0] => item[1].to_i}
  end
end
