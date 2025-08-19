class RemoveWbdNumberFromGames < ActiveRecord::Migration
  def change
    remove_column :games, :wbd_number, :string
  end
end
