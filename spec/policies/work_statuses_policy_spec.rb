require 'rails_helper'

RSpec.describe WorkStatusesPolicy do
  subject { ManualsPolicy.new(user, WorkStatusesController) }

  context "when user is not logged in" do
    let(:user) { nil }

    it { should_not permit_action(:index) }
  end

  context "when user logged in" do
    context "without permission" do
      let(:user) { FactoryGirl.create(:user) }

      it { should_not permit_action(:index) }
    end

    context "with permission" do
      let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [permission]) }
      let(:user) { FactoryGirl.create(:user, user_group: user_group) }

      context "HIDE permit" do
        let(:permission) { FactoryGirl.build(:permission, category: WorkStatusesController.permission_category, key: WorkStatusesController.permission_key, permit: Permission::HIDE_PERMIT) }

        it { should_not permit_action(:index) }
      end

      context "READ permit" do
        let(:permission) { FactoryGirl.build(:permission, category: WorkStatusesController.permission_category, key: WorkStatusesController.permission_key, permit: Permission::READ_PERMIT) }

        it { should permit_action(:index) }
      end

      context "EDIT permit" do
        let(:permission) { FactoryGirl.build(:permission, category: WorkStatusesController.permission_category, key: WorkStatusesController.permission_key, permit: Permission::EDIT_PERMIT) }

        it { should permit_action(:index) }
      end
    end

    context "is permanent enabled" do
      let(:user) { FactoryGirl.create(:user, is_permanent: true) }

      it { should permit_action(:index) }
    end
  end
end
