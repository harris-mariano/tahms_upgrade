require 'rails_helper'

RSpec.describe ApplicationPolicy do
  subject { ApplicationPolicy.new(user, record) }

  Permission::MODELS.each do |model_name|
    describe model_name do
      let(:record)   { FactoryGirl.build(model_name.underscore.to_sym) }

      context "when user not logged in" do
        let(:user) {nil}

        it { should_not permit_admin(:index) }
        it { should_not permit_admin(:show) }
        it { should_not permit_admin(:edit) }
        it { should_not permit_admin(:destroy) }
      end

      # TODO: when the record is user and is permanent
      context "when user logged in" do
        context "without permission" do
          let(:user) { FactoryGirl.create(:user) }

          it { should_not permit_admin(:index) }
          it { should_not permit_admin(:show) }
          it { should_not permit_admin(:edit) }
          it { should_not permit_admin(:destroy) }
        end

        context "with permission" do
          let(:category) { model_name == UserGroup.name ? Permission::ADMIN_CATEGORY : Permission::MODEL_CATEGORY }
          let(:key) { model_name == UserGroup.name ? :permission_settings : model_name }
          let(:permission) { FactoryGirl.build(:permission, category: category, key: key, permit: permit) }
          let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [permission]) }
          let(:user) { FactoryGirl.create(:user, user_group: user_group) }

          context "HIDE permit" do
            let(:permit) { Permission::HIDE_PERMIT }

            it { should_not permit_admin(:index) }
            it { should_not permit_admin(:show) }
            it { should_not permit_admin(:edit) }
            it { should_not permit_admin(:destroy) }
          end

          context "READ permit" do
            let(:permit) { Permission::READ_PERMIT }

            it { should permit_admin(:index) }
            it { should permit_admin(:show) }
            it { should_not permit_admin(:edit) }
            it { should_not permit_admin(:destroy) }
          end

          context "EDIT permit" do
            let(:permit) { Permission::EDIT_PERMIT }

            it { should permit_admin(:index) }
            it { should permit_admin(:show) }
            it { should permit_admin(:edit) }
            it { should permit_admin(:destroy) }
          end
        end

        context "is permanent enabled" do
          let(:user) { FactoryGirl.create(:user, is_permanent: true) }

          it { should permit_admin(:index) }
          it { should permit_admin(:show) }
          it { should permit_admin(:edit) }
          it { should permit_admin(:destroy) }
        end
      end
    end
  end
end