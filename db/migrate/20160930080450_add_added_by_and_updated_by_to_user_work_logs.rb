class AddAddedByAndUpdatedByToUserWorkLogs < ActiveRecord::Migration
  def change
    add_column :user_work_logs, :added_by, :integer
    add_column :user_work_logs, :updated_by, :integer
  end
end
