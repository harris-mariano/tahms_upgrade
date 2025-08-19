class RemoveOssNumberFromGames < ActiveRecord::Migration
  def change
    remove_column :games, :oss_number, :string
  end
end
