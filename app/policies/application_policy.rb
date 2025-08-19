class ApplicationPolicy
  attr_reader :user, :record, :current_category, :action_object

  def initialize(user, record)
    @user   = user || User.new
    @record = record

    @current_user_group = @user.user_group || @user.build_user_group rescue UserGroup.new
    @request_method     = "get"

    @action_object = record

    preload_user_group
  end

  def request_method=(value)
    @request_method = value
  end

  {
    index: [Permission::READ_PERMIT, Permission::EDIT_PERMIT],
    show: [Permission::READ_PERMIT, Permission::EDIT_PERMIT],
    create: [Permission::EDIT_PERMIT],
    new: [Permission::EDIT_PERMIT],
    update: [Permission::EDIT_PERMIT],
    edit: [Permission::EDIT_PERMIT],
    destroy: [Permission::EDIT_PERMIT]
  }.each do |action_name, expected_permits|
    define_method "#{action_name}?" do
      has_permit?(action_name, expected_permits)
    end
  end

  def scope
    Pundit.policy_scope!(user, record.class)
  end

  def rails_admin?(action)
    if action.to_s.in?(Permission::ADMIN_OBJECTS.map(&:key).map(&:to_s))
      @current_category = Permission::ADMIN_CATEGORY

      has_permit?(action, permit_expected)
    else
      @current_category = Permission::MODEL_CATEGORY
      case action
      when :dashboard, :show_in_app
        false
      when :index, :show, :export, :show_in
        if record.is_a?(UserGroup) || record == UserGroup
          has_permit?(:permission_settings, [Permission::EDIT_PERMIT, Permission::READ_PERMIT])
        else
          has_permit?(action, [Permission::EDIT_PERMIT, Permission::READ_PERMIT])
        end
      when :destroy, :edit, :new, :remove_lock, :history
        if record.is_a?(UserGroup) || record == UserGroup
          has_permit?(:permission_settings, [Permission::EDIT_PERMIT])
        elsif action == :destroy && record.is_a?(User)
          if has_permit?(action, [Permission::EDIT_PERMIT])
            !record.is_permanent?
          else
            false
          end
        else
          has_permit?(action, [Permission::EDIT_PERMIT])
        end
      when :human_cost_matrix, :set_order
        has_permit?(action, permit_expected)
      else
        raise ::Pundit::NotDefinedError, "unable to find policy #{action} for #{record}."
      end
    end
  end

  def has_permit?(action, expected_permit)
    return true if @user && @user.is_permanent?

    permission(action).permit.in?(expected_permit)
  end

  def permission(action = nil)
    set_action_object(action)
    preload_user_group

    @current_user_group.permissions.find{|permission| permission.category == category && permission.key.to_s == key.to_s } || Permission.build_permission(@action_object, @user.user_group_id)
  end

  def set_action_object(action = nil)
    if action && action.to_sym.in?(Permission::ADMINS)
      @action_object = RailsAdmin::Config::Actions.find(action.to_sym)
    else
      @action_object = @record.nil? ? ApplicationRecord : @record
    end
  end

  def category
    @action_object.permission_category rescue nil
  end

  def key
    @action_object.permission_key rescue nil
  end

  def permit_expected
    @request_method == "get" ? [Permission::READ_PERMIT, Permission::EDIT_PERMIT] : [Permission::EDIT_PERMIT]
  end

  def can_acces_all_branch?
    return true if user && user.is_permanent?

    permission.access_all_branch?
  end

  # TODO: check usage
  def current_user_group
    @user.user_group || @user.build_user_group rescue UserGroup.new
  end

  def preload_user_group
    ActiveRecord::Associations::Preloader.new.preload(@current_user_group, :permissions) unless @current_user_group.permissions.loaded?
  end

  def allow_filter(record_class)
    @user.user_id == Admin::DEFAULT_USER_ID || (@user.user_group.present? && @user.user_group.permissions.present? && @user.user_group.permissions.find_by(key: record_class.name).access_all_branch)
  end

  class Scope
    attr_reader :record, :scope

    def initialize(record, scope)
      @user   = record
      @scope  = scope

      params = { key: @scope.permission_key, category: @scope.permission_category }
      extra  = { access_all_branch: @user.is_permanent?, permit: (@user.is_permanent? ? Permission::EDIT_PERMIT : Permission::HIDE_PERMIT) }

      @permission = (@user.user_group.permissions.where(params).first rescue nil) || Permission.new(params.merge(extra))
    end

    def resolve
      scope
    end
  end
end
