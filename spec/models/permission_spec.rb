require 'rails_helper'


RSpec.describe Permission, type: :model do

  let(:permission){FactoryGirl.create(:permission)}
  subject{permission}

  describe "Active Record Associations" do
    it { is_expected.to belong_to :user_group }
    it { is_expected.to validate_uniqueness_of(:key).scoped_to(:category, :user_group_id) }
    it { is_expected.to validate_presence_of :user_group }
    it { is_expected.to validate_presence_of :permit }
    it { is_expected.to validate_presence_of :category }
    it { is_expected.to validate_presence_of :key }
    it { is_expected.to validate_inclusion_of(:permit).in_array([Permission::READ_PERMIT, Permission::EDIT_PERMIT, Permission::HIDE_PERMIT]) }
    it { is_expected.to validate_inclusion_of(:category).in_array([Permission::MODEL_CATEGORY, Permission::ADMIN_CATEGORY, Permission::FRONT_CATEGORY]) }
    it { is_expected.to validate_inclusion_of(:key).in_array([Permission::MODELS, Permission::ADMINS, Permission::FRONTS].flatten.map(&:to_s)) }
  end

  describe "responsiveness" do
    it {should respond_to(:key)}
    it {should respond_to(:category)}
    it {should respond_to(:permit)}
    it {should respond_to(:user_group)}
    it {should respond_to(:access_all_branch)}
  end

  describe "delete permission" do
    before(:each) do
      @id = permission.id
      expect(Permission.exists?(@id)).to be true
    end

    it "should delete permission" do
      Permission.destroy(@id)
      expect(Permission.exists?(@id)).to be false
    end
  end

  describe "permission_item" do
    let(:user_group) { FactoryGirl.create(:user_group) }
    let(:permission) { FactoryGirl.create(:permission, key: User.permission_key, category: Permission.permission_category, user_group: user_group)}

    subject { permission.permission_item}

    it {should be == User}
  end

  describe "Self#build_permission" do
    subject { Permission.build_permission(Permission, 1)}

    it {is_expected.to_not be_nil}
    it { expect{Permission.build_permission(Permission, 1)}.to_not change{Permission.count}}
  end

  describe "Self#create_permission" do
    let(:user_group) {FactoryGirl.create(:user_group)}

    subject { Permission.create_permission(Permission, user_group.id)}

    it {is_expected.to_not be_nil}
    it { expect{Permission.create_permission(User, user_group.id)}.to change{Permission.count}.by(1)}
  end
end
