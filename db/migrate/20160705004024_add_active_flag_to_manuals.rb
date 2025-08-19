class AddActiveFlagToManuals < ActiveRecord::Migration
  def change
    add_column :manuals, :active_flag, :integer
  end
end
