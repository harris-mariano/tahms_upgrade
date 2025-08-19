class RemoveColumnWorkEndDateFromUserWorkLogs < ActiveRecord::Migration
  def up
    remove_column :user_work_logs, :work_end_date
  end

  def down
    add_column :user_work_logs, :work_end_date, :date
  end
end
