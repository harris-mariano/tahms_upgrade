module PermissibleHelper
  def permission_link(permission)
    case permission.category
    when Permission::MODEL_CATEGORY
      return nil if permission.permission_item.in?([UserGroup])

      rails_admin.index_path(model_name: RailsAdmin::AbstractModel.new(permission.permission_item).to_param) rescue '#'
    when Permission::ADMIN_CATEGORY
      rails_admin.send("#{permission.permission_item.key}_path") rescue '#'
    when Permission::FRONT_CATEGORY
      context = controller.is_a?(RailsAdmin::MainController) ? main_app : self

      controller_klas = permission.permission_item
      accepted_action = (controller_klas.action_methods & ["index", "new"]).first

      if accepted_action.nil?
        if controller_klas.in?([LocalesController, TimezonesController])
          controller_klas = ProfilesController
          accepted_action = "settings" # TODO: make this index
        else
          return nil
        end
      end

      context.url_for(controller: controller_klas.controller_name, action: accepted_action) rescue '#'
    end
  end

  def permission_title(permit)
    {Permission::READ_PERMIT => I18n.t("admin.legends.read"), Permission::EDIT_PERMIT => I18n.t("admin.legends.edit"), Permission::HIDE_PERMIT => I18n.t("admin.legends.hidden")}[permit]
  end

  def permission_name(permission)
    case permission.category
    when Permission::MODEL_CATEGORY
      permission.permission_item.model_name.human
    when Permission::ADMIN_CATEGORY
      I18n.t("admin.actions.#{permission.permission_item.i18n_key}.title")
    when Permission::FRONT_CATEGORY
      I18n.t(permission.permission_item.i18n_key)
    end
  rescue
    permission.key.to_s.titleize
  end

  def permission_icon(permit)
    {Permission::READ_PERMIT => 'eye', Permission::EDIT_PERMIT => 'pencil', Permission::HIDE_PERMIT => 'ban'}[permit]
  end

  def permission_icon_for(type, value)
    if type == :branch
      value ? 'sitemap' : 'map-pin'
    elsif type == :permit
      {Permission::READ_PERMIT => 'eye', Permission::EDIT_PERMIT => 'pencil', Permission::HIDE_PERMIT => 'ban'}[value]
    end
  end

  def permission_color_for(type, value)
    case type
    when :branch
      value ? 'default' : 'warning'
    when :permit
      {
        Permission::READ_PERMIT => 'info',
        Permission::EDIT_PERMIT => 'success',
        Permission::HIDE_PERMIT => 'danger'
      }[value]
    when :category
      {
        Permission::MODEL_CATEGORY => 'success',
        Permission::ADMIN_CATEGORY => 'danger',
        Permission::FRONT_CATEGORY => 'warning'
      }[value]
    end
  end

  # TODO: combine with permission_icon_description
  def permission_description_icon(permission)
    toggle  = { toggle: :tooltip, placement: :top, container: :body }
    title   = "#{permission_name(permission)}: #{describe_permission(permission)}"

    data    = { value: permission.permit, category: permission.category, key: permission.key, group_id: permission.user_group_id }.merge(toggle)
    span_cl = "label label-#{permission_color_for(:permit, permission.permit)} permission-permit-for-#{permission.user_group_id}"
    result  = content_tag :span, nil, class: span_cl, title: title, data: data do
      content_tag :i, nil, class: "fa fa-#{permission_icon_for(:permit, permission.permit)}"
    end

    if permission.branchable?
      span_data  = { value: permission.access_all_branch, category: permission.category, key: permission.key, group_id: permission.user_group_id }.merge(toggle)
      span_class = "label label-#{permission_color_for(:branch, permission.access_all_branch)} permission-branch-for-#{permission.user_group_id} #{'hidden' if permission.permit == Permission::HIDE_PERMIT}"
      result    += content_tag :span, nil, class: span_class, title: title, data: span_data do
        content_tag :i, nil, class: "fa fa-#{permission_icon_for(:branch, permission.access_all_branch)}"
      end
    end

    result
  end

  def permission_icon_description(item, user_group)
    permission = permission_for(item, user_group: user_group)

    permission_description_icon(permission)
  end

  def describe_permission(permission)
    if permission.permit == Permission::HIDE_PERMIT
      I18n.t("admin.legends.hidden")
    else
      message = "#{I18n.t("admin.legends.read")}#{ '/' + I18n.t("admin.legends.edit") unless permission.permit == Permission::READ_PERMIT }"

      message += ":#{ permission.access_all_branch ? I18n.t('labels.permission_branch_true') : I18n.t('labels.permission_branch_false') }" if permission.branchable?

      message
    end
  end
end
