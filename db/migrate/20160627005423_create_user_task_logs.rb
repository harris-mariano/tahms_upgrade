class CreateUserTaskLogs < ActiveRecord::Migration
  def change
    create_table :user_task_logs do |t|
      t.datetime :task_start
      t.datetime :task_end
      t.datetime :deleted_at
      t.integer :count
      t.text :comment

      t.integer :action_id
      t.integer :category_id
      t.integer :game_id
      t.integer :user_id
      t.integer :user_work_log_id
    end
  end
end
