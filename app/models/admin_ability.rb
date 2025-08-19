# Everything here works only for Rails Admin part
class AdminAbility
  include CanCan::Ability
  def initialize(user)
    user ||= User.new
  end
end
