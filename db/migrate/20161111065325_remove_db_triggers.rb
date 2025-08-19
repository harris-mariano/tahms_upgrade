class RemoveDbTriggers < ActiveRecord::Migration
  def change
    drop_trigger("user_work_logs_validations_insert", "user_work_logs")
    drop_trigger("user_work_logs_validations_update", "user_work_logs")
    drop_trigger("user_task_logs_validations_insert", "user_task_logs")
    drop_trigger("user_task_logs_validations_update", "user_task_logs")
  end
end
