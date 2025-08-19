require 'rails_helper'

describe UserTeam, :type => :model do
  
  describe "Active Record Associations" do
    it { is_expected.to have_many :users }
    it { is_expected.to have_and_belong_to_many :games }
    it { is_expected.to validate_presence_of :name }
    it { is_expected.to validate_uniqueness_of :name }
  end
  
  describe "Responsiveness" do
    it { should respond_to(:name) }
    it { should respond_to(:users) }
    it { should respond_to(:games) }
  end
  
  describe "delete user team" do
    let(:user_team) { FactoryGirl.create(:user_team, name: "User Team 1") }
    subject {user_team}
    
    before(:each) do
      @id = user_team.id
      expect(UserTeam.exists?(@id)).to be true
    end
    
    it "should delete user team" do
      UserTeam.destroy(@id)
      expect(UserTeam.exists?(@id)).to be false
    end
  end
  
end