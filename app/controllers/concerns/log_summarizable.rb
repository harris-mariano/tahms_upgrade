module LogSummarizable
  extend ActiveSupport::Concern

  # FIXME: Modify Implementation. The code is too long
  def get_accomplishment_data
    conditions = {}
    categories = MainCategory.includes(:sub_categories).all
    from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
    to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
    date_cond  = UserWorkLog.between_condition(from_time, to_time)
    options    = {add_summary: true, add_average: true, include_count: true}

    conditions[:users] = {}
    conditions[:users][:user_team_id] = params[:team_id] unless params[:team_id].blank?
    conditions[:users][:branch_id]    = params[:branch_id] unless params[:branch_id].blank?
    conditions[:users][:id]           = params[:user_id] unless params[:user_id].blank?
    conditions.delete(:users) if conditions[:users].blank?

    conditions[:action_id] = params[:action_id] + categories.select{|c| c.name != DefaultProperties::MainCategories::WORK}.flat_map(&:sub_category_ids)

    login_time  = UserWorkLog.joins(:user).where(conditions.except(:action_id)).summarize(from_time, to_time, [], options).entries.first
    login_count = login_time["record_count"].to_i rescue 1

    summary_scope = UserTaskLog.joins(:user, :user_work_log).where(date_cond).where(conditions).work_invalidated(false)
    log_count_opt = options.except(:include_count).merge(include_log_count: true)

    category_summary = summary_scope.summarize(from_time, to_time, :category_id, options.merge(count: login_count))
    actions_summary  = summary_scope.summarize(from_time, to_time, :action_id, log_count_opt)
    games_summary    = summary_scope.summarize(from_time, to_time, :game_id, log_count_opt)

    category_summary_items = Hash[category_summary.entries.map{|item| [item["category_id"], item]}]
    action_summary_items   = Hash[actions_summary.entries.map{|item| [item["action_id"], item]}]
    game_summary_items     = Hash[games_summary.entries.map{|item| [item["game_id"], item]}]

    sub_category_objects = []
    action_summary_sum   = 0

    recalled = []
    recalled << {
      summary_time: login_time["summary_time"],
      average_time: login_time["summary_average_time"],
             count: login_count,
              type: Admin::Fields::Accomplishments::ZERO_SUMMARY_TYPE,
               key: I18n.t("labels.total_login_time")
    }

    categories.each do |category|
      target = category_summary_items[category.id] || {}

      recalled << {
        summary_time: target["summary_time"],
        average_time: target["summary_average_time"],
               count: "-",
                type: Admin::Fields::Accomplishments::ZERO_SUMMARY_TYPE,
                 key: category.name
      }

      action_summary_sum += (target["summary_time"] || 0)
      sub_category_items  = category.sub_categories.map{|sub_category| item_summary(sub_category, action_summary_items, Admin::Fields::Accomplishments.const_get("#{category.name.upcase}_SUMMARY_TYPE")) }
      sub_category_count  = sub_category_items.map{|i| i[:count]}.compact.sum
      sub_category_sum    = sub_category_items.map{|i| i[:summary_time]}.compact.sum

      sub_category_objects += sub_category_items
      sub_category_objects << {
        summary_time: sub_category_sum,
        average_time: sub_category_sum / (sub_category_count.zero? ? 1 : sub_category_count),
               count: sub_category_count,
                type: Admin::Fields::Accomplishments.const_get("#{category.name.upcase}_SUMMARY_TYPE"),
                 for: Admin::Fields::TOTAL,
                 key: I18n.t("labels.real_aht")
      } if category.en_name == DefaultProperties::MainCategories::WORK
    end

    recalled << {
      summary_time: (login_time["summary_time"].to_i || 0) - action_summary_sum,
      average_time: ((login_time["summary_time"].to_i || 0) - action_summary_sum)/(login_count.zero? ? 1 : login_count),
             count: "-",
              type: Admin::Fields::Accomplishments::ZERO_SUMMARY_TYPE,
               key: I18n.t("labels.blank_time")
    }

    game_items = Game.all.map{|game| item_summary(game, game_summary_items, Admin::Fields::Accomplishments::GAME_SUMMARY_TYPE) }

    game_summary_time = game_items.map{|gi| gi[:summary_time]}.compact.sum
    game_total_count  = game_items.map{|gi| gi[:count]}.compact.sum

    recalled += sub_category_objects
    recalled += game_items
    recalled << {
      summary_time: game_summary_time,
      average_time: (game_summary_time / (game_total_count.zero? ? 1 : game_total_count)),
             count: game_total_count,
              type: Admin::Fields::Accomplishments::GAME_SUMMARY_TYPE,
               key: I18n.t("labels.total"),
               for: Admin::Fields::TOTAL
    }

    template = {0=>[], 1=>[], 2=>[], 3=>[], 4=>[], 5=>[]}
    data     = recalled.group_by{|object| object[:type] }
    data.merge(template){|key, old_v, new_v| old_v }
  end

  def item_summary(item, summary_items, type)
    summary_item = summary_items[item.id] || {}

    {
      id: item.id,
      key: item.name,
      summary_time: summary_item["summary_time"],
      average_time: summary_item["summary_average_time"],
      count: summary_item["log_count"],
      type: type#Admin::Fields::Accomplishments.const_get("#{action.main_category.name.upcase}_SUMMARY_TYPE")
    }
  end
end
