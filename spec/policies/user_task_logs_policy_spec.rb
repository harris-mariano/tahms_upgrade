require 'rails_helper'

RSpec.describe UserTaskLogsPolicy do
  subject { ManualsPolicy.new(user, UserTaskLogsController) }

  context "when user is not logged in" do
    let(:user) { nil }

    it { should_not permit_action(:index) }
    it { should_not permit_action(:update) }
    it { should_not permit_action(:destroy) }
  end

  context "when user logged in" do
    context "without permission" do
      let(:user) { FactoryGirl.create(:user) }

      it { should_not permit_action(:index) }
      it { should_not permit_action(:update) }
      it { should_not permit_action(:destroy) }
    end

    context "with permission" do
      let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [permission]) }
      let(:user) { FactoryGirl.create(:user, user_group: user_group) }

      context "HIDE permit" do
        let(:permission) { FactoryGirl.build(:permission, category: UserTaskLogsController.permission_category, key: UserTaskLogsController.permission_key, permit: Permission::HIDE_PERMIT) }

        it { should_not permit_action(:index) }
        it { should_not permit_action(:update) }
        it { should_not permit_action(:destroy) }
      end

      context "READ permit" do
        let(:permission) { FactoryGirl.build(:permission, category: UserTaskLogsController.permission_category, key: UserTaskLogsController.permission_key, permit: Permission::READ_PERMIT) }

        it { should permit_action(:index) }
        it { should_not permit_action(:update) }
        it { should_not permit_action(:destroy) }
      end

      context "EDIT permit" do
        let(:permission) { FactoryGirl.build(:permission, category: UserTaskLogsController.permission_category, key: UserTaskLogsController.permission_key, permit: Permission::EDIT_PERMIT) }

        it { should permit_action(:index) }
        it { should permit_action(:update) }
        it { should permit_action(:destroy) }
      end
    end

    context "is permanent enabled" do
      let(:user) { FactoryGirl.create(:user, is_permanent: true) }

      it { should permit_action(:index) }
      it { should permit_action(:update) }
      it { should permit_action(:destroy) }
    end
  end
end
