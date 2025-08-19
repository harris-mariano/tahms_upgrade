class AddTimestampsForLogs < ActiveRecord::Migration
  def change
    change_table(:user_task_logs) { |t| t.timestamps }
    change_table(:user_work_logs) { |t| t.timestamps }
  end
end
