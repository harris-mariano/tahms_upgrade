require 'rails_helper'

RSpec.describe TimezonesPolicy do
  subject { TimezonesPolicy.new(user, TimezonesController) }

  context "when user is not logged in" do
    let(:user) { nil }

    it { is_expected.not_to permit_action(:update) }
  end

  context "when user logged in" do
    context "without permission" do
      let(:user) { FactoryGirl.create(:user) }

      it { is_expected.not_to permit_action(:update) }
    end

    context "with permission" do
      let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [permission]) }
      let(:user) { FactoryGirl.create(:user, user_group: user_group) }

      context "HIDE permit" do
        let(:permission) { FactoryGirl.build(:permission, category: TimezonesController.permission_category, key: TimezonesController.permission_key, permit: Permission::HIDE_PERMIT) }

        it { is_expected.not_to permit_action(:update) }
      end

      context "READ permit" do
        let(:permission) { FactoryGirl.build(:permission, category: TimezonesController.permission_category, key: TimezonesController.permission_key, permit: Permission::READ_PERMIT) }

        it { is_expected.not_to permit_action(:update) }
      end

      context "EDIT permit" do
        let(:permission) { FactoryGirl.build(:permission, category: TimezonesController.permission_category, key: TimezonesController.permission_key, permit: Permission::EDIT_PERMIT) }

        it { is_expected.to permit_action(:update) }
      end
    end

    context "is permanent enabled" do
      let(:user) { FactoryGirl.create(:user, is_permanent: true) }

      it { is_expected.to permit_action(:update) }
    end
  end
end
