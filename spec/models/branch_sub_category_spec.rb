require 'rails_helper'

describe BranchSubCategory, :type => :model do
  
  describe "Active Record Associations" do
    it { is_expected.to belong_to :branch } 
    it { is_expected.to belong_to :sub_category } 
  end
  
  describe "Responsiveness" do
    it { should respond_to :branch }
    it { should respond_to :sub_category }
    it { should respond_to :position }
  end
  
  describe "destroy branch sub-category" do
    let!(:branch) { FactoryGirl.create(:branch) }
    let!(:main_category) { FactoryGirl.create(:main_category) }
    let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
    let!(:branch_sub_category) { FactoryGirl.create(:branch_sub_category, branch: branch, sub_category: sub_category, position: 1) }
    
    before(:each) do
      @id = branch_sub_category.id
      expect(BranchSubCategory.exists?(@id)).to be true
    end
    
    it "should destroy branchgame" do
      expect{BranchSubCategory.destroy(@id)}.to change{BranchSubCategory.count}.by(-1)
      expect(BranchSubCategory.exists?(@id)).to be false
    end
  end
end