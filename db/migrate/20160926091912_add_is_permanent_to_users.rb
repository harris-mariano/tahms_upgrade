class AddIsPermanentToUsers < ActiveRecord::Migration
  def change
    add_column :users, :is_permanent, :bool, default: false
  end
end
