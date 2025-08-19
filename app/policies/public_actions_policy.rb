class PublicActionsPolicy < HeadlessPolicy
  def index?
    true
  end

  def server_time?
    true
  end

  def change_locale?
    true
  end
end