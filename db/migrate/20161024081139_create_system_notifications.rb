class CreateSystemNotifications < ActiveRecord::Migration
  def change
    create_table :system_notifications do |t|
      t.text :details
      t.string :message_key
      t.integer :notification_type
      t.boolean :read, default: false
      t.references :target, polymorphic: true, index: true
      t.references :user, index: true

      t.timestamps null: false
    end
    add_foreign_key :system_notifications, :users
  end
end
