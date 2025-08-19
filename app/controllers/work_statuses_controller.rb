# FIXME: Clean code
class WorkStatusesController < ApplicationController
  def index
    params[:date_scope] = RadioScope::DAILY if params[:date_scope].blank?
    params[:scope] = User.name.underscore if params[:scope].blank?
    modify_from_to_params!

    conditions = {}
    from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
    to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
    options    = {add_summary: true, add_average: true, include_log_count: true}
    grouping   = :user_id
    categories = MainCategory.all

    key   = :user_id
    items = []

    if params[:scope] == User.name.underscore
      conditions[:user_id] = current_user.id
      items << current_user
    elsif params[:scope] == UserTeam.name.underscore
      conditions[:users] = { user_team_id: current_user.user_team_id }
      grouping = {user: :user_team_id}
      key = :user_team_id
      items << current_user.user_team
    end

    @common_category_key_names = categories.collect{|x| x.name.downcase }
    @valid_time = true

    if (params[:date_scope] == RadioScope::DAILY && (to_time - from_time) > (Time.days_in_month(from_time.month, from_time.year)).days) || (params[:date_scope] == RadioScope::MONTHLY && (to_time - from_time) > (Date.gregorian_leap?(from_time.year) ? 366 : 365).days)
      @valid_time = false
    else
      mean_averages = "GROUP_CONCAT(#{UserTaskLog.duration_arel(from: from_time, to: to_time).to_sql} SEPARATOR ',') as mean"

      games_summary = UserTaskLog.select(mean_averages).select("games.name as game_name").joins(:user, :game).where(conditions).work_invalidated(false).summarize(from_time, to_time, :game_id, options)
      @mapped_games = Hash[games_summary.entries.map{|item| [item["game_id"], item]}].deep_symbolize_keys

      date_cond  = UserWorkLog.between_condition(from_time, to_time)
      total_login_time = UserWorkLog.joins(:user).where(conditions).summarize(from_time, to_time, grouping, {add_summary: true, add_average: true, include_count: true})
      all_login_count  = total_login_time.entries.first["record_count"].to_i rescue 1
      category_summary = UserTaskLog.joins(:user, :user_work_log).where(date_cond).where(conditions).work_invalidated(false).summarize(from_time, to_time, [:category_id, grouping], options)

      work_log_info = Hash[total_login_time.entries.map{|item| [item[key.to_s], item]}]
      task_log_info = category_summary.entries.group_by {|category| category[key.to_s] }

      @work_log_object = items.inject({}) do |result, item|
        item_data   = {name: item.name, id: item.id}
        work_target = work_log_info[item.id].blank? ? {"summary_time" => 0, "no_data" => true} : work_log_info[item.id]

        task_target = task_log_info[item.id] || {}
        by_category = Hash[task_target.map{|item| [item["category_id"], item]}]
        work_time   = 0

        categories.each do |category|
          item_data["#{category.name.downcase}_time".to_sym] = (by_category[category.id] || {})["summary_time"].to_i
          item_data["#{category.name.downcase}_percent".to_sym] = (((by_category[category.id] || {})["summary_time"].to_i) / work_target["summary_time"].to_f) * 100
          work_time += item_data["#{category.name.downcase}_time".to_sym]
        end

        bank_time = (work_target["summary_time"] - work_time)
        blank_percent = (bank_time/work_target["summary_time"].to_f) * 100

        item_data.merge!(blank_time: bank_time, blank_percent: blank_percent, no_data: work_target["no_data"]).each do |key, value|
          item_data[key] = 0 if value.is_a?(Numeric) && (value < 0 || (value.is_a?(Float) && value.nan?))
        end

        result.merge(item.id => item_data)
      end

      date_type = params[:date_scope] == RadioScope::MONTHLY ? '%B %Y' : '%m/%d/%Y'
      date_item = (from_time.to_date..to_time.to_date).map{|date| date.strftime(date_type) }
      tasks_summary = UserTaskLog.select("IFNULL(task_end, NOW()) AS task_end").joins(:user).where(conditions).work_invalidated(false).summarize(from_time, to_time, :id, options)
      grouped_tasks = tasks_summary.entries.map(&:symbolize_keys).group_by{|task| task[:task_end].in_time_zone.strftime(date_type) }

      @summarized_daily = date_item.inject([]) do |summary, date|
        tasks = grouped_tasks[date]
        summary_times = tasks.nil? ? 0 : tasks.map{|task| task[:summary_time].to_i }.sort
        length_center = tasks.nil? ? 0 : summary_times.length / 2
        median_time = tasks.nil? ? 0 : (summary_times.length.even? ? ((summary_times[length_center] + summary_times[length_center]) / 2) : summary_times[length_center])
        total_count = tasks.nil? ? 0 : tasks.map{|task| task[:log_count]}.sum
        average_time = tasks.nil? ? 0 : (summary_times.sum / summary_times.length)

        summary + [{average_time: average_time, median_time: median_time, total_count: total_count, date: date}]
      end

      @largest_sum_time = @summarized_daily.map{|d| d[:total_count]}.max
      @largest_average_time = @summarized_daily.map{|d| d[:average_time]}.max
      @maximum_vaxis_tick_2 = (roundTo @largest_average_time.to_i, ( 4 * (10 ** (getOrderOfMagnitude(@largest_average_time.to_i) - 1)) )).floor

      @maximum_vaxis_tick_2 = 8 if @maximum_vaxis_tick_2.zero?
      @maximum_vaxis_tick_2 = (@maximum_vaxis_tick_2 / 4.0).ceil * 4 # 5 ticks but starts with 0
    end
  end

  def self.i18n_key
    'labels.work_status_graphs'
  end
end
