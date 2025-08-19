# NOTE: HeadlessPolicy will be solely used by FRONT Category
class HeadlessPolicy < Struct.new(:user, :controller, :request_method)
  attr_reader :user, :controller, :request_method

  def initialize(user, controller, request_method = :get)
    @user = user || User.new
    @controller = controller
    @request_method = request_method

    @current_user_group = @user.user_group || @user.build_user_group rescue UserGroup.new

    ActiveRecord::Associations::Preloader.new.preload(@current_user_group, :permissions) unless @current_user_group.permissions.loaded?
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
      has_permit?(expected_permits)
    end
  end

  def permission
    @current_user_group.permissions.find{|permission| permission.category == category && permission.key.to_s == key.to_s } || Permission.build_permission(@controller, @user.user_group_id)
  end

  def category
    @controller.permission_category
  end

  def key
    @controller.permission_key
  end

  def can_acces_all_branch?
    return true if user && user.is_permanent?

    permission.access_all_branch?
  end

  def has_permit?(expected_permit)
    return true if @user && @user.is_permanent?

    permission.permit.in?(expected_permit)
  end

  def permit_expected(action)
    @request_method == "get" ? [Permission::READ_PERMIT, Permission::EDIT_PERMIT] : [Permission::EDIT_PERMIT]
  end

end
