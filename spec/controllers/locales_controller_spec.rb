require 'spec_helper'

RSpec.describe LocalesController, :type => :controller do

  let!(:team_banana) { FactoryGirl.create(:user_team, name: "Team Banana") }
  let!(:manila) { FactoryGirl.create(:branch, name: "Manila") }

  before :each do
    controller.class.skip_before_filter :check_user_ip
  end

  describe "PUT #update" do
    let!(:locale_permission) { FactoryGirl.create(:permission, category: LocalesController.permission_category, key: LocalesController.permission_key) }
    let!(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [locale_permission]) }


    context "non-xhr request" do
        describe "change locale to japanese" do
          let!(:user) { FactoryGirl.create(:user, timezone: "philippines", locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

          before(:each) do
            sign_in user
            @request.env['HTTP_REFERER'] = settings_profiles_path
            expect(user.locale).to eq(Locale::ENGLISH.to_s)
            put :update, settings: { "locale" => Locale::JAPANESE.to_s }
          end

          it "should change language" do
            expect(user.locale).to eq(Locale::JAPANESE.to_s)
          end
        end

        describe "change locale to english" do
          let!(:user) { FactoryGirl.create(:user, timezone: "japan", locale: Locale::JAPANESE, user_team: team_banana, branch: manila, user_group: user_group) }

          before(:each) do
            sign_in user
            @request.env['HTTP_REFERER'] = settings_profiles_path
            expect(user.locale).to eq(Locale::JAPANESE.to_s)
            put :update, settings: { "locale" => Locale::ENGLISH.to_s }
          end

          it "should change language" do
            expect(user.locale).to eq(Locale::ENGLISH.to_s)
          end
        end

        describe "unsuccessful update" do
          let!(:user) { FactoryGirl.create(:user, timezone: "philippines", locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

          before(:each) do
            sign_in user
            expect(user.locale).to eq(Locale::ENGLISH.to_s)
            @request.env['HTTP_REFERER'] = settings_profiles_path
            put :update, settings: { "locale" => nil }
          end

          subject { response }

          it { is_expected.to_not be_success }
          it "should redirect to referer" do
            expect(response).to redirect_to(@request.env['HTTP_REFERER'])
          end
        end
    end
    context "xhr request" do
      describe "successful update" do
        describe "change locale to japanese" do
          let!(:user) { FactoryGirl.create(:user, timezone: "philippines", locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

          before(:each) do
            sign_in user
            expect(user.locale).to eq(Locale::ENGLISH.to_s)
            xhr :put, :update, settings: { "locale" => Locale::JAPANESE.to_s }
          end

          it "should change language" do
            expect(user.locale).to eq(Locale::JAPANESE.to_s)
          end
        end

        describe "change locale to english" do
          let!(:user) { FactoryGirl.create(:user, timezone: "japan", locale: Locale::JAPANESE, user_team: team_banana, branch: manila, user_group: user_group) }

          before(:each) do
            sign_in user
            expect(user.locale).to eq(Locale::JAPANESE.to_s)
            xhr :put, :update, settings: { "locale" => Locale::ENGLISH.to_s }
          end

          it "should change language" do
            expect(user.locale).to eq(Locale::ENGLISH.to_s)
          end
        end
      end

      describe "unsuccessful update" do
        let!(:user) { FactoryGirl.create(:user, timezone: "philippines", locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group) }

        before(:each) do
          sign_in user
          expect(user.locale).to eq(Locale::ENGLISH.to_s)
          @request.env['HTTP_REFERER'] = settings_profiles_path
          xhr :put, :update, settings: { "locale" => nil }
        end

        subject { response }

        it { is_expected.to_not be_success }
        it "should have 440 response" do
          expect(response.status).to eq(API::ResponseCodes::VALIDATION_FAILED)
        end
      end
    end
  end

  describe "#user_not_authorized" do
    let!(:locale_permission_2) { FactoryGirl.create(:permission, category: LocalesController.permission_category, key: LocalesController.permission_key, permit: Permission::HIDE_PERMIT) }
    let!(:user_group_2) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [locale_permission_2]) }
    let!(:user) { FactoryGirl.create(:user, timezone: "philippines", locale: Locale::ENGLISH, user_team: team_banana, branch: manila, user_group: user_group_2) }

    before(:each) do
      sign_in user
      @request.env['HTTP_REFERER'] = root_path
    end

    context "xhr request" do
      before(:each) do
        xhr :put, :update, settings: { "locale" => Locale::JAPANESE.to_s }
      end
      subject { response }

      it { is_expected.to_not be_success }
      it "should have 403 response" do
        expect(response.status).to eq(API::ResponseCodes::UNAUTHORIZED)
      end
    end

    context "non-xhr request" do
      before(:each) do
        put :update, settings: { "locale" => Locale::JAPANESE.to_s }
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
      expect(LocalesController.i18n_key).to eq("labels.locale")
    end
  end


end