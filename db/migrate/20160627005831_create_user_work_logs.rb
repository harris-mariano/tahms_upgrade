class CreateUserWorkLogs < ActiveRecord::Migration
  def change
    create_table :user_work_logs do |t|
      t.datetime :work_start
      t.datetime :work_end
      t.datetime :deleted_at
      t.date :work_end_date

      t.integer :user_id
    end
  end
end
