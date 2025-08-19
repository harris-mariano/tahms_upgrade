class CreateBranchGames < ActiveRecord::Migration
  def change
    create_table :branch_games do |t|
      t.column :branch_id, :integer
      t.column :game_id, :integer
      t.column :position, :integer
      t.timestamps null: false
    end
  end
end
