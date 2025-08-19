require 'rails_helper'

describe BranchGame, :type => :model do
  
  describe "Active Record Associations" do
    it { is_expected.to belong_to :branch } 
    it { is_expected.to belong_to :game } 
  end
  
  describe "Responsiveness" do
    it { should respond_to :branch }
    it { should respond_to :game }
    it { should respond_to :position }
    it { should respond_to :user_team_id }
  end
  
  describe "destroy branch game" do
    let!(:branch) { FactoryGirl.create(:branch) }
    let!(:game) { FactoryGirl.create(:game) }
    let!(:user_team) { FactoryGirl.create(:user_team) }
    let!(:branch_game) { FactoryGirl.create(:branch_game, branch: branch, game: game, user_team_id: user_team.id) }
    
    before(:each) do
      @id = branch_game.id
      expect(BranchGame.exists?(@id)).to be true
    end
    
    it "should destroy branchgame" do
      expect{BranchGame.destroy(@id)}.to change{BranchGame.count}.by(-1)
      expect(BranchGame.exists?(@id)).to be false
    end
  end
end