class AddAddedByAndUpdatedByToUserTaskLogs < ActiveRecord::Migration
  def change
    add_column :user_task_logs, :added_by, :integer
    add_column :user_task_logs, :updated_by, :integer
  end
end
