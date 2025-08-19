class AddWbdNumberToGames < ActiveRecord::Migration
  def change
    add_column :games, :wbd_number, :string
  end
end
