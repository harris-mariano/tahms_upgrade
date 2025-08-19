class MainPolicy < HeadlessPolicy
  def index?
    has_permit?([Permission::READ_PERMIT, Permission::EDIT_PERMIT])
  end

  def new?
    has_permit?([Permission::READ_PERMIT, Permission::EDIT_PERMIT])
  end

  def create?
    has_permit?([Permission::EDIT_PERMIT])
  end

  def current?
    has_permit?([Permission::READ_PERMIT, Permission::EDIT_PERMIT])
  end

  def end_task?
    has_permit?([Permission::EDIT_PERMIT])
  end

  def end_work?
    has_permit?([Permission::EDIT_PERMIT])
  end
end