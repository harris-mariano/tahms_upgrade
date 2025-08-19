class AddDeviseToUsers < ActiveRecord::Migration
  def change
    create_table :users do |t|
      ## Database authenticatable
      t.string :user_id,            null: false, default: ""
      t.string :encrypted_password, null: false, default: ""

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      ## Trackable
      t.integer  :sign_in_count, default: 0, null: false
      t.datetime :current_sign_in_at
      t.datetime :last_sign_in_at
      t.string   :current_sign_in_ip
      t.string   :last_sign_in_ip

      ## Normal user attributes
      t.string :name
      t.datetime :deleted_at
      t.text :sign_in_detail_hash
      t.string :timezone
      t.string :locale

      ## Associations
      t.integer :user_team_id
      t.integer :branch_id

      t.timestamps null: false
    end

    add_index :users, :user_id,              unique: true
    add_index :users, :reset_password_token, unique: true
    add_index :users, :deleted_at
  end
end
