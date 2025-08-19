class AddUserTeamIdToBranchGame < ActiveRecord::Migration
  def change
    add_column :branch_games, :user_team_id, :integer
    BranchGame.all.destroy_all
    BranchSubCategory.all.destroy_all
  end
end
