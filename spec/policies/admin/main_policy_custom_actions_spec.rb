require 'rails_helper'

RSpec.describe ApplicationPolicy do
  subject { ApplicationPolicy.new(user, nil) }

  Permission::ADMIN_OBJECTS[0..2].each do |custom_action|
    context "when user not logged in" do
      let(:user) {nil}

      it { should_not permit_admin(custom_action.key) }
    end

    context "when user logged in" do
      context "without permission" do
        let(:user) { FactoryGirl.create(:user) }

        it { should_not permit_admin(custom_action.key) }
      end

      context "with permission" do
        let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [permission]) }
        let(:user) { FactoryGirl.create(:user, user_group: user_group) }
        let(:permission) { FactoryGirl.build(:permission, category: custom_action.permission_category, key: custom_action.permission_key, permit: permit) }

        context "HIDE permit" do
          let(:permit) { Permission::HIDE_PERMIT }

          it { should_not permit_admin(custom_action.key) }
        end

        context "READ permit" do
          let(:permit) { Permission::READ_PERMIT }

          it { should permit_admin(custom_action.key) }
        end

        context "EDIT permit" do
          let(:permit) { Permission::EDIT_PERMIT }

          it { should permit_admin(custom_action.key) }
        end
      end

      context "is permanent enabled" do
        let(:user) { FactoryGirl.create(:user, is_permanent: true) }

        it { should permit_admin(custom_action.key) }
      end
    end
  end
end