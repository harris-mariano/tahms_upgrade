require 'spec_helper'

RSpec.describe TimezonesController, :type => :controller do

  let!(:team_banana) { FactoryGirl.create(:user_team, name: "Team Banana") }
  let!(:manila) { FactoryGirl.create(:branch, name: "Manila") }

  before :each do
    controller.class.skip_before_filter :check_user_ip
  end

  describe "PUT #update" do
    let!(:timezone_permission) { FactoryGirl.create(:permission, category: TimezonesController.permission_category, key: TimezonesController.permission_key) }
    let!(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [timezone_permission]) }

    describe "change timezone to japan" do
        let!(:user) { FactoryGirl.create(:user, timezone: Timezone::SELECTED_TIMEZONE.keys.first, locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

        before(:each) do
          sign_in user
          @request.env['HTTP_REFERER'] = settings_profiles_path
          expect(user.timezone).to eq(Timezone::SELECTED_TIMEZONE.keys.first)
          put :update, settings: Timezone::SELECTED_TIMEZONE.keys.last
        end

        it "should change timezone" do
          expect(user.timezone).to eq(Timezone::SELECTED_TIMEZONE.keys.last)
        end
    end

    describe "change timezone to philippines" do
        let!(:user) { FactoryGirl.create(:user, timezone: Timezone::SELECTED_TIMEZONE.keys.last, locale: Locale::JAPANESE, user_team: team_banana, branch: manila, user_group: user_group) }

        before(:each) do
          sign_in user
          @request.env['HTTP_REFERER'] = settings_profiles_path
          expect(user.timezone).to eq(Timezone::SELECTED_TIMEZONE.keys.last)
          put :update, settings: Timezone::SELECTED_TIMEZONE.keys.first
        end

        it "should change timezone" do
          expect(user.timezone).to eq(Timezone::SELECTED_TIMEZONE.keys.first)
        end
    end

    describe "unsuccessful update" do
        let!(:user) { FactoryGirl.create(:user, timezone: Timezone::SELECTED_TIMEZONE.keys.first, locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

        before(:each) do
          sign_in user
          expect(user.timezone).to eq(Timezone::SELECTED_TIMEZONE.keys.first)
          @request.env['HTTP_REFERER'] = settings_profiles_path
          put :update, settings: { "timezone" => nil }
        end

        subject { response }
        it { is_expected.to_not be_success }

        it "should have 440 response" do
          expect(response.status).to eq(API::ResponseCodes::VALIDATION_FAILED)
        end
    end
  end

  describe "#user_not_authorized" do
    let!(:timezone_permission_2) { FactoryGirl.create(:permission, category: TimezonesController.permission_category, key: TimezonesController.permission_key, permit: Permission::HIDE_PERMIT) }
    let!(:user_group_2) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [timezone_permission_2]) }
    let!(:user) { FactoryGirl.create(:user, timezone: Timezone::SELECTED_TIMEZONE.keys.first, locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group_2) }

    before(:each) do
      sign_in user
      @request.env['HTTP_REFERER'] = root_path
    end

    context "xhr request" do
      before(:each) do
        xhr :put, :update, settings: { "timezone" => Timezone::SELECTED_TIMEZONE.keys.first }
      end

      subject { response }

      it { is_expected.to_not be_success }
      it "should have 403 response" do
        expect(response.status).to eq(API::ResponseCodes::UNAUTHORIZED)
      end
    end

    context "non-xhr request" do
      before(:each) do
        put :update, settings: { "timezone" => Timezone::SELECTED_TIMEZONE.keys.first }
      end

      subject { response }

      it { is_expected.to_not be_success }
      it "should redirect to referer" do
        expect(response).to redirect_to(@request.env['HTTP_REFERER'])
      end
    end
  end

  describe "#self.i18n_key" do
    it "should output translation" do
      expect(TimezonesController.i18n_key).to eq("labels.time_zone_settings")
    end
  end

end