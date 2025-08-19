module FeaturesHelper
  def login_with(user_id, password)
    visit new_user_session_path
    fill_in 'user_user_id', with: user_id
    fill_in 'user_password', with: password
    click_button I18n.t('labels.log_in')
  end

  def login
    user = create(:user)
    visit new_user_session_path
    fill_in 'user_user_id', with: user.user_id
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')
  end

  include Warden::Test::Helpers

  def sign_in(resource_or_scope, resource = nil)
    resource ||= resource_or_scope
    scope = Devise::Mapping.find_scope!(resource_or_scope)
    login_as(resource, scope: scope)
  end

  def sign_out(resource_or_scope)
    scope = Devise::Mapping.find_scope!(resource_or_scope)
    logout(scope)
  end

  def find_or_create(class_sym, all = false, conditions = {})
    klass = class_sym.to_s.classify.constantize
    scope = klass.where(conditions)

    item = all ? scope : scope.first
    item || FactoryGirl.create(class_sym, conditions)
  end
end
