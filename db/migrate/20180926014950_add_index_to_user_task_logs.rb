class AddIndexToUserTaskLogs < ActiveRecord::Migration
  def change
    add_index :user_task_logs, :user_work_log_id
    add_index :user_task_logs, :user_id
  end
end
