class ChangeWorkLogsColumns < ActiveRecord::Migration
  def change
    remove_column :user_work_logs, :added_by, :integer
    add_reference :user_work_logs, :added_by, foreign_key: true
    remove_column :user_work_logs, :updated_by, :integer
    add_reference :user_work_logs, :updated_by, foreign_key: true
  end
end
