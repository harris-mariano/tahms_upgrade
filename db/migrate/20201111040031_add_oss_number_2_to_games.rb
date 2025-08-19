class AddOssNumber2ToGames < ActiveRecord::Migration
  def change
    add_column :games, :oss_number, :string
  end
end
