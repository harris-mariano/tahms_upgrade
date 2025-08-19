module ApplicationHelper
  include PermissibleHelper

  def is_notifiable?(object)
    !object.read? if object.is_a? SystemNotification
  end
  # TODO: support combinations (i.e.: \e[40;38;5;82mHello\e[30;48;5;82m)
  def ansi_to_html(data)
    ANSI::SUPPORTED.each do |key|
      case key
      when *ANSI::FONT_STYLE.keys
        # Disabling
        #data.gsub!(/\e\[#{key}m/,"<span style=\"font-style:#{ANSI::FONT_STYLE[key]}\">")
      when *ANSI::DECORATION.keys
        data.gsub!(/\e\[#{key}m/,"<span style=\"text-decoration:#{ANSI::DECORATION[key]}\">")
      when *ANSI::FORE_COLOR.keys
        data.gsub!(/\e\[#{key}m/,"<span style=\"color:#{ANSI::FORE_COLOR[key]}\">")
      when *ANSI::BACK_COLOR.keys
        data.gsub!(/\e\[#{key}m/,"<span style=\"background-color:#{ANSI::BACK_COLOR[key]}\">")
      when *ANSI::TERMINAROR
        data.gsub!(/\e\[#{key}m/,"</span>")
      end
    end

    return data
  end

  def bool_icon(bool)
    bool ? 'check' : 'times'
  end

  def top_level_items
    {
      Manual.model_name.human(count: 2) => {path: rails_admin.site_manual_path, action: "site_manual"},
      Setting.model_name.human(count: 2) => {path: rails_admin.admin_settings_path, action: "admin_settings"},
      Permission.model_name.human(count: 2) => {path: rails_admin.permission_settings_path, action: "permission_settings"}
    }
  end

  def top_level_navigation
    main_policy = policy(:application)
    top_links   = []

    top_level_items.each do |key, value|
      if main_policy.rails_admin?(value[:action])
        class_name = "selected" if controller_name == "main" && action_name == value[:action]
        top_links << content_tag(:li, data: {model: key}, class: "root_link #{value[:action]}_root_link #{class_name}") do
          link_to key, value[:path]
        end
      end
    end

    ([content_tag(:hr)] + top_links).join().html_safe
  end

  def create_sortable_thead(column_label, sort_value)
    data = { sort: sort_value }

    if params[:sort] == sort_value
      data[:direction] = params[:direction] || game_statistics_default_sort(sort_value)
    else
      data[:direction] = game_statistics_default_sort(sort_value)
    end

    content_tag :th, class: "sortable #{ 'current' if params[:sort] == sort_value }", data: data do
      content_tag(:i, "", class: "#{ params[:sort] == sort_value ? {'desc' => 'icon-chevron-up', 'asc' => 'icon-chevron-down'}[data[:direction]] : '' }") +
      content_tag(:span, column_label)
    end
  end

  def game_statistics_default_sort(column)
    {Admin::Sort::UserRank::TOTAL_WORK_TIME => Sort::DESCENDING, Admin::Sort::UserRank::AVERAGE_WORK_TIME => Sort::ASCENDING, Admin::Sort::UserRank::TOTAL_COUNT => Sort::DESCENDING}[column]
  end

  def add_system_message
    # For now only Manual
    if manual = Manual.where(active_flag: Manual::ACTIVE, updated_at: (1.week.ago..Time.current)).first
      if manual.try("#{I18n.locale}_downloadable?")
        content_tag :div, id: "system-announcement" do
          content_tag :p do
            content_tag(:i, "", class: "fa fa-bullhorn") +
            I18n.t("messages.new_manual_announcement") +
            link_to(manual_path(id: manual.id), target: "_blank") do
              content_tag(:i, "", class: "fa fa-file") + " #{I18n.t('actions.download')}"
            end
          end
        end
      end
    end
  end

  def add_footer_site_manual_link
    if manual = Manual.where(active_flag: Manual::ACTIVE).first
      unless manual.try("#{I18n.locale}_file_data".to_sym).blank?
        item_url  = controller.is_a?(RailsAdmin::MainController) ? main_app.manual_path(id: manual.id) : manual_path(id: manual.id)
        separator = content_tag :span, " | "
        span_link = content_tag :span, class: "project-hover" do
          link_to(Manual.model_name.human, item_url, target: "_blank")
        end

        separator + span_link
      end
    end
  end

  def format_data(value)
    keys = @common_category_key_names.dup + ['blank']
    value_point_label, graph_data = [], []

    keys.each do |name|
      value_point_label << {percent: number_to_percentage(value["#{name}_percent".to_sym], precision: 1), time: duration_string(value["#{name}_time".to_sym])}

      if params[:chart_type] == Admin::Fields::TodayStatus::PIE_GRAPH
        graph_data[0] = (graph_data[0] || []) << [name.upcase, value["#{name}_percent".to_sym]]
      else
        graph_data << [[value["#{name}_percent".to_sym], 1, (value["#{name}_percent".to_sym] <= 3) ? nil : number_to_percentage(value["#{name}_percent".to_sym], precision: 1)]]
      end
    end

    [value_point_label, graph_data]
  end

  def format_pie_data(value)
    keys = @common_category_key_names.dup + ['blank']
    value_point_label, graph_data = [], []

    keys.each do |name|
      value_point_label << {percent: number_to_percentage(value["#{name}_percent".to_sym], precision: 1), time: duration_string(value["#{name}_time".to_sym])}

      graph_data[0] = (graph_data[0] || []) << [name.upcase, value["#{name}_percent".to_sym]]
    end

    [value_point_label, graph_data]
  end

  def accomp_table_color(type)
    if type == Admin::Fields::Accomplishments::ZERO_SUMMARY_TYPE
      "light-blue-bg"
    elsif type == Admin::Fields::Accomplishments::GAME_SUMMARY_TYPE
      "light-green-bg"
    else
      "peach-bg"
    end
  end

  def hotkey_list
    [
      {label: t("labels.select_model", model_name: MainCategory.model_name.human), data: Hotkeys::TaskForm::Category},
      {label: t("labels.select_model", model_name: SubCategory.model_name.human), data: Hotkeys::TaskForm::Action},
      {label: t("labels.select_model", model_name: Game.model_name.human), data: Hotkeys::TaskForm::Game},
      {label: I18n.t("labels.boost"), data: Hotkeys::TaskForm::GameBoost},
      {label: UserTaskLog.human_attribute_name(:comment), data: Hotkeys::TaskForm::Comment},
      {label: UserTaskLog.human_attribute_name(:count), data: Hotkeys::TaskForm::Count},
      {label: I18n.t("actions.refresh"), data: Hotkeys::TaskForm::Refresh},
      {label: I18n.t("actions.start_task"), data: Hotkeys::TaskForm::StartEndButton},
      {label: I18n.t("actions.end_task"), data: Hotkeys::TaskForm::StartEndButton},
      {label: I18n.t("actions.close"), data: Hotkeys::TaskForm::CloseErrors},
      {label: I18n.t("actions.view_history"), data: Hotkeys::TaskLogs::Toggle}
    ]
  end

  def hotkey_combination(constant)
    container = content_tag :span do
      [constant::MAIN, constant::SUB, constant::ID].compact.map {|key| content_tag :span, key, class: "label"}.join(" + ").html_safe
    end
  end

  def versions_path_link
    url = (controller.is_a?(RailsAdmin::MainController) ? main_app : self).about_version_path(page: :version)

    current_page?(url) ? "#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}" : link_to("#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}", url)
  end

  def home_path_link
    url = controller.is_a?(RailsAdmin::MainController) ? main_app.root_path : root_path

    current_page?(url) ? I18n.t("labels.home") : link_to(I18n.t("labels.home"), url)
  end

  def settings_path_link
    url = controller.is_a?(RailsAdmin::MainController) ? main_app.settings_profiles_path : settings_profiles_path

    current_page?(url) ? I18n.t("labels.settings") : link_to(I18n.t("labels.settings"), url)
  end

  def wiki_path_link
    url = controller.is_a?(RailsAdmin::MainController) ? main_app.wiki_profiles_path : wiki_profiles_path

    current_page?(url) ? I18n.t("labels.wiki") : link_to(I18n.t("labels.wiki"), url)
  end

  def list_bindings(object)
    if object.blank?
      "-"
    elsif object.is_a?(ActiveRecord::Base)
      link_to(object.name, rails_admin.show_path(object.class.name.underscore, object.id))
    else
      object
    end
  end

  def sortable(column, title=nil)
    title ||= column.titleize
    css_class = ( column == params[:sort] ) ? "current #{params[:direction]}" : "current asc"
    direction = (column == params[:sort] && params[:direction] == "asc") ? "desc" : "asc"
    link_to title, { :sort => column, :direction => direction }, :class => css_class
  end

  def time_duration(start_time, end_time)
    if end_time && start_time
      time_diff = (start_time - end_time).to_i.abs

      duration_string(time_diff)
    end
  end

  def time_duration_average(start_time, end_time, count)
    if end_time && start_time
      time_diff = (start_time - end_time).to_i.abs / (count || 1)

      duration_string(time_diff)
    end
  end

  def get_human_cost_scope_title(scope)
    case scope
    when Company.name.underscore
      I18n.t('labels.human_cost_scopes.company')
    when Game.name.underscore
      I18n.t('labels.human_cost_scopes.game')
    when SubCategory.name.underscore
      I18n.t('labels.human_cost_scopes.sub_category')
    end
  end

  def format_chart_text_value(key, value)
    value = BigDecimal("0") if value.is_a?(BigDecimal) && (value.nan? || !value.finite?)

    case key
    when /cost/
      raw "#{ request.format.to_sym != :html ? '¥' : '&#165;' }#{(value || 0).round(2)}"
    when /duration/
      duration_string value
    else
      value
    end
  end

  def get_median_from_string(string)
    arrayed = string.split(",").reject{|item| item.strip == "" }.map(&:to_i).sort
    center  = arrayed.length / 2

    arrayed.length.even? ? ((arrayed[center] + arrayed[center]) / 2) : arrayed[center]
  end

  def duration_string(initial_time_diff)
    return initial_time_diff if initial_time_diff == "-"

    time_diff = initial_time_diff.to_i

    hrs = time_diff / 3600
    time_diff -= hrs * 3600

    mins = time_diff / 60
    time_diff -= mins * 60

    secs = time_diff

    "#{hrs.to_s.rjust(2,'0')}:#{mins.to_s.rjust(2,'0')}:#{secs.to_s.rjust(2,'0')}"
  end

  def start_work_message
    if x_endwork > 0
      "<span style=\"color: #f0ad4e;\"><i class=\"fa fa-exclamation-triangle fa-3x fa-pull-left\"></i></span>#{I18n.t('messages.already_ended_number_of_work', count: x_endwork)} #{I18n.t('messages.start_new_one_prompt')}".html_safe
    else
      I18n.t('messages.ready_for_work_prompt')
    end
  end

  def admin_sortable(column, title = nil)
    title ||= column.titleize
    css_class = ["header", "pjax", "#{column}_field"]
    sort_properties = {
      model_name: @action.template_name,
      :sort => column,
    }

    if column == params[:sort]
      if params[:sort_reverse]
        params.except!(:sort_reverse)
        css_class << "headerSortUp"
      else
        sort_properties[:sort_reverse] = true
        css_class << "headerSortDown"
      end
    end

    css_class << (params[:sort_reverse] ? "headerSortUp" : "headerSortDown") if params[:sort] == column

    content_tag(:th, title, class: css_class, data: { href: rails_admin.index_path(params.merge(sort_properties)) })
  end

  def admin_array_to_link(array, klass)
    if can_view?(klass)
      link_to array[1], rails_admin.show_path(model_name: klass.name, id: array[0])
    else
      array[1]
    end
  end

  def get_raw_locale
    requested_locale = current_user ? current_user.locale : (params[:locale] || cookies[:locale])

    Locale::ALLOWABLE_LOCALES.include?(requested_locale.to_sym) ? requested_locale : I18n.default_locale rescue I18n.default_locale
  end

  private

  def x_endwork
    current_user.user_work_logs.where(work_end: (Date.today.in_time_zone.beginning_of_day..Date.today.in_time_zone.end_of_day)).count
  end

  def is_action_checked(id)
    if(params[:action_id].present?)
      if params[:action_id].is_a?(Array)
        params[:action_id].map(&:to_s).include?(id.to_s)
      else
        params[:action_id].to_s == id.to_s
      end
    else
      true
    end
  end

end
