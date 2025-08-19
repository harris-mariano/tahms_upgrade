class HumanCostPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      condition = { branch_id: @user.branch_id } unless @permission.access_all_branch?

      HumanCost.where(condition)
    end
  end
end