require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

RailsAdmin::Config::Actions::Base.module_eval do
  register_class_option :permission_category do
    Permission::ADMIN_CATEGORY
  end

  register_class_option :permission_key do
    self.key
  end

  register_class_option :restrict_branch? do
    false
  end

  register_class_option :policy_class do
    ApplicationPolicy
  end

  register_instance_option :permission_category do
    self.class.permission_category
  end

  register_instance_option :permission_key do
    self.class.permission_key
  end

  register_instance_option :restrict_branch? do
    self.class.restrict_branch?
  end
end