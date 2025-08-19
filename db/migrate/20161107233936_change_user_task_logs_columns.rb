class ChangeUserTaskLogsColumns < ActiveRecord::Migration
  def change
    remove_column :user_task_logs, :added_by, :integer
    add_reference :user_task_logs, :added_by, foreign_key: true
    remove_column :user_task_logs, :updated_by, :integer
    add_reference :user_task_logs, :updated_by, foreign_key: true
  end
end
