class UserPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      condition = { branch_id: @user.branch_id } unless @permission.access_all_branch?

      User.where(condition)
    end
  end
end