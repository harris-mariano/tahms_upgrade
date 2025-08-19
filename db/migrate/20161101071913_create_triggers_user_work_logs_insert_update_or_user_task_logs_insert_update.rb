class CreateTriggersUserWorkLogsInsertUpdateOrUserTaskLogsInsertUpdate < ActiveRecord::Migration
  def up
    drop_trigger("user_work_logs_validations_insert", "user_work_logs")
    drop_trigger("user_work_logs_validations_update", "user_work_logs")
    drop_trigger("user_task_logs_validations_insert", "user_task_logs")
    drop_trigger("user_task_logs_validations_update", "user_task_logs")

    create_trigger("user_work_logs_validations_insert").
        on("user_work_logs").
        before(:insert).
        name("user_work_logs_validations_insert") do
          Triggers::WORK_LOG
        end

    create_trigger("user_work_logs_validations_update").
        on("user_work_logs").
        before(:update).
        name("user_work_logs_validations_update") do
          Triggers::WORK_LOG
        end

    create_trigger("user_task_logs_validations_insert").
        on("user_task_logs").
        before(:insert).
        name("user_task_logs_validations_insert") do
          Triggers::TASK_LOG
        end

    create_trigger("user_task_logs_validations_update").
        on("user_task_logs").
        before(:update).
        name("user_task_logs_validations_update") do
          Triggers::TASK_LOG
        end
  end

  def down
    drop_trigger("user_work_logs_validations_insert", "user_work_logs")
    drop_trigger("user_work_logs_validations_update", "user_work_logs")
    drop_trigger("user_task_logs_validations_insert", "user_task_logs")
    drop_trigger("user_task_logs_validations_update", "user_task_logs")
  end
end
