class AddColumnLockedByIdAndLockedAtToUserGroup < ActiveRecord::Migration
  def change
    add_column :user_groups, :locked_by_id, :integer
    add_column :user_groups, :locked_at, :datetime
  end
end
