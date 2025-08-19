RailsAdmin::ApplicationHelper.module_eval do
  #Separates Task/Work Logs in left navbar
  def navigation(nodes_stack, nodes, level = 0)
    nodes.reject{|n| n.abstract_model.model_name.in?(Permission::EXCLUDED_MODELS.map(&:name)) }.collect do |node|
      main_action = Admin::DefaultRoot.const_defined?(node.abstract_model.model_name, false) ? Admin::DefaultRoot.const_get(node.abstract_model.model_name) : Admin::DefaultRoot::DEFAULT
      model_param = node.abstract_model.to_param
      url         = url_for(action: main_action, controller: 'rails_admin/main', model_name: model_param)
      level_class = " nav-level-#{level}" if level > 0
      nav_icon = node.navigation_icon ? %(<i class="#{node.navigation_icon}"></i>).html_safe : ''
      li = content_tag :li, data: {model: model_param} do
        link_to nav_icon + capitalize_first_letter(node.label_plural), url, class: "pjax#{level_class}"
      end

      if node.label_plural == I18n.t('activerecord.models.human_cost.other')
        li = content_tag :li, data: {model: model_param} do
          link_to nav_icon + I18n.t('activerecord.models.human_cost.rails_admin_nav'), url, class: "pjax#{level_class}"
        end
      end
      divider = node.label_plural == I18n.t('activerecord.models.user_task_log.other') ? "<hr>" : ""

      divider + li + navigation(nodes_stack, nodes_stack.select { |n| n.parent.to_s == node.abstract_model.model_name }, level + 1)
    end.join.html_safe
  end

  # Removes 'Export selected items' from 'Selected items' menu
  def bulk_menu(abstract_model = @abstract_model)
    actions = actions(:bulkable, abstract_model)
    return '' if actions.empty?
    content_tag :li, class: 'dropdown', style: 'float:right' do
      content_tag(:a, class: 'dropdown-toggle', data: {toggle: 'dropdown'}, href: '#') { t('admin.misc.bulk_menu_title').html_safe + '<b class="caret"></b>'.html_safe } +
        content_tag(:ul, class: 'dropdown-menu', style: 'left:auto; right:0;') do
          actions.collect do |action|
            if action.action_name.to_s != "export"
              content_tag :li do
                link_to wording_for(:bulk_link, action), '#', onclick: "jQuery('#bulk_action').val('#{action.action_name}'); jQuery('#bulk_form').prop('action', '#{bulk_delete_path(model_name: @abstract_model.to_param)}'); jQuery('#bulk_form').submit(); return false;"
              end
            end
          end.join.html_safe
        end
    end.html_safe
  end

end
