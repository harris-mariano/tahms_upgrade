class UserTaskLogPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      if @user.user_id == Admin::DEFAULT_USER_ID || (@user.user_group.present? && @user.user_group.permissions.present? && @user.user_group.permissions.find_by(key: "UserTaskLog").access_all_branch)
        UserTaskLog.all
      else
        UserTaskLog.where(user_id: @user.branch.try(:users))
      end
    end
  end
end