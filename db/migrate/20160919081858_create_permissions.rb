class CreatePermissions < ActiveRecord::Migration
  def change
    create_table :permissions do |t|
      t.string :key
      t.integer :category
      t.integer :permit
      t.boolean :access_all_branch
      t.integer :user_group_id

      t.timestamps null: false
    end
  end
end
