class AddForcedEndColumnToUserWorkLogs < ActiveRecord::Migration
  def change
    add_column :user_work_logs, :forced_end, :boolean, default: false
  end
end
