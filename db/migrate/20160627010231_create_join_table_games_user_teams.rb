class CreateJoinTableGamesUserTeams < ActiveRecord::Migration
  def change
    create_join_table :games, :user_teams do |t|
      # t.index [:game_id, :user_team_id]
      # t.index [:user_team_id, :game_id]
    end
  end
end
