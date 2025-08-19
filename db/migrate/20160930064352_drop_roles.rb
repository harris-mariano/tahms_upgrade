class DropRoles < ActiveRecord::Migration
  def change
    drop_table :roles  if ActiveRecord::Base.connection.table_exists? :roles
    drop_table :role_users  if ActiveRecord::Base.connection.table_exists? :role_users
  end
end
