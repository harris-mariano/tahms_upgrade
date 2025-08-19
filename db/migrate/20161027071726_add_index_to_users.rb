class AddIndexToUsers < ActiveRecord::Migration
  def change
    remove_index :users, :user_id if index_exists?(:users, :user_id)
    add_index :users, [:user_id, :deleted_at],  unique: true
  end
end
