require 'rails_helper'

RSpec.describe MainPolicy do
  subject { MainPolicy.new(user, MainController) }

  context "when user is not logged in" do
    let(:user) { nil }

    it { should_not permit_action(:new) }
    it { should_not permit_action(:create) }
    it { should_not permit_action(:current) }
    it { should_not permit_action(:end_task) }
    it { should_not permit_action(:end_work) }
  end

  context "when user logged in" do
    context "without permission" do
      let(:user) { FactoryGirl.create(:user) }

      it { should_not permit_action(:new) }
      it { should_not permit_action(:create) }
      it { should_not permit_action(:current) }
      it { should_not permit_action(:end_task) }
      it { should_not permit_action(:end_work) }
    end

    context "with permission" do
      let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [main_permission]) }
      let(:user) { FactoryGirl.create(:user, user_group: user_group) }

      context "HIDE permit" do
        let(:main_permission) { FactoryGirl.build(:permission, category: MainController.permission_category, key: MainController.permission_key, permit: Permission::HIDE_PERMIT) }

        it { should_not permit_action(:new) }
        it { should_not permit_action(:create) }
        it { should_not permit_action(:current) }
        it { should_not permit_action(:end_task) }
        it { should_not permit_action(:end_work) }
      end

      context "READ permit" do
        let(:main_permission) { FactoryGirl.build(:permission, category: MainController.permission_category, key: MainController.permission_key, permit: Permission::READ_PERMIT) }

        it { should permit_action(:new) }
        it { should_not permit_action(:create) }
        it { should permit_action(:current) }
        it { should_not permit_action(:end_task) }
        it { should_not permit_action(:end_work) }
      end

      context "EDIT permit" do
        let(:main_permission) { FactoryGirl.build(:permission, category: MainController.permission_category, key: MainController.permission_key, permit: Permission::EDIT_PERMIT) }

        it { should permit_action(:new) }
        it { should permit_action(:create) }
        it { should permit_action(:current) }
        it { should permit_action(:end_task) }
        it { should permit_action(:end_work) }
      end
    end

    context "is permanent enabled" do
      let(:user) { FactoryGirl.create(:user, is_permanent: true) }

      it { should permit_action(:new) }
      it { should permit_action(:create) }
      it { should permit_action(:current) }
      it { should permit_action(:end_task) }
      it { should permit_action(:end_work) }
    end
  end
end
