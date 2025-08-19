class UserWorkLogPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if @user.user_id == Admin::DEFAULT_USER_ID || (@user.user_group.present? && @user.user_group.permissions.present? && @user.user_group.permissions.find_by(key: "UserWorkLog").access_all_branch)
        UserWorkLog.all
      else
        UserWorkLog.where(user_id: @user.try(:branch).try(:users))
      end
    end
  end
end