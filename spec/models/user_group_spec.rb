require 'rails_helper'

RSpec.describe UserGroup, type: :model do

  describe "Active Record Associations" do
    it { is_expected.to validate_presence_of :name }
    it { is_expected.to validate_uniqueness_of :name }
    it { is_expected.to have_many(:users).dependent(:restrict_with_error) }
    it { is_expected.to have_many(:permissions).dependent(:delete_all) }
  end

  describe "Responsiveness" do
    it { should respond_to(:name) }
    it { should respond_to(:users) }
    it { should respond_to(:permissions) }
  end

  describe "delete user group" do
    let!(:user_group){ FactoryGirl.create(:user_group, name: "User Group 1") }
    let!(:permission) { FactoryGirl.create(:permission, user_group: user_group) }

    before(:each) do
      @id = user_group.id
    end

    it "should delete user group and perform dependent operations" do
      permission_id = permission.id
      expect{UserGroup.destroy(@id)}.to change{UserGroup.count}
      expect(Permission.exists?(permission_id)).to be false
    end
  end

end
