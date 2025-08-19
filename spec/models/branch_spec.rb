require 'rails_helper'

RSpec.describe Branch, type: :model do
  let(:branch){ FactoryGirl.create(:branch) }
  subject {branch}

  describe "responsiveness" do
    it {should respond_to(:id)}
    it {should respond_to(:name)}
    it {should respond_to(:users)}
    it {should respond_to(:human_costs)}
    it {should respond_to(:games)}
    it {should respond_to(:sub_categories)}
  end
  
  describe "Active Record Associations" do
    it { is_expected.to validate_presence_of :name }
    it { is_expected.to validate_uniqueness_of :name }
    it { is_expected.to have_many :users }
    it { is_expected.to have_many :human_costs }
    it { is_expected.to have_many :branch_games }
    it { is_expected.to have_many :branch_sub_categories }
    it { is_expected.to have_many(:games).through(:branch_games)}
    it { is_expected.to have_many(:sub_categories).through(:branch_sub_categories)}
  end
  
  describe "#delete_branch" do
    before(:each) do
      @id = branch.id
      expect(Branch.exists?(@id)).to be true
    end

    it "should delete branch" do
      Branch.destroy(@id)
      expect(Branch.exists?(@id)).to be false
    end
  end

end
