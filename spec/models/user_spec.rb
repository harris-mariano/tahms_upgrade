require 'rails_helper'

describe User, :type => :model do
  let(:user) { FactoryGirl.create(:user) }
  let(:user_team) {FactoryGirl.create(:user_team)}

  subject {user}

  describe "Active Record Associations" do
    it {is_expected.to belong_to(:user_team)}
    it {is_expected.to belong_to(:branch)}
    it {is_expected.to belong_to(:user_group)}
    it {is_expected.to have_many(:user_task_logs)}
    it {is_expected.to have_many(:user_work_logs)}

    it {is_expected.to validate_presence_of :name}
    it {is_expected.to validate_presence_of :user_team}
    it {is_expected.to validate_presence_of :branch}
    it {is_expected.to validate_presence_of :timezone}
    it {is_expected.to validate_presence_of :locale}
    it {is_expected.to validate_presence_of(:password).on(:create)}

    it {is_expected.to validate_uniqueness_of(:name)}

    context "if encrypted_password_changed?" do
      before(:each) do
        allow(user).to receive(:encrypted_password_changed?).and_return(true)
      end

      it { is_expected.to validate_length_of(:password).is_at_least(8) }
      it { is_expected.to validate_presence_of(:password_confirmation) }
    end

    it {is_expected.to validate_inclusion_of(:timezone).in_array(Timezone::SELECTED_TIMEZONE.keys)}
    it {is_expected.to validate_inclusion_of(:locale).in_array(Locale::ALLOWABLE_LOCALES.map(&:to_s))}

    context "check uniqueness of user with whitespace" do
      let!(:user) { FactoryGirl.create(:user) }
      let(:user_fail) { FactoryGirl.build(:user, :user_id => "    #{user.user_id}") }
      let(:user_pass) { FactoryGirl.build(:user, user_id: user.user_id + " some addition") }

      it "should not be valid" do
        expect(user_fail).to be_invalid
      end

      it "should be valid" do
        expect(user_pass).to be_valid
      end
    end

    context "checks uniqueness of user_id" do
      let!(:user) { FactoryGirl.create(:user) }

      context "when duplicate user_id record is deleted" do
        let(:other_user) { FactoryGirl.build(:user, :user_id => user.user_id) }

        before do
          user.delete
          other_user.valid?
        end

        subject { other_user.errors.keys }

        it { is_expected.to include(:user_id)}
      end
      context "when duplicate user_id record is exists" do
        let(:other_user) { FactoryGirl.build(:user, user_id: user.user_id) }

        before { other_user.valid? }

        subject { other_user.errors.keys }

        it { is_expected.to include(:user_id)}
      end
    end

    context "check presence of user" do
      let(:user_fail) { FactoryGirl.build(:user, user_id: nil) }
      let(:user_pass) { FactoryGirl.build(:user, user_id: "Some user id") }

      it "should be invalid without a user id" do
        expect(user_fail).to be_invalid
      end

      it "should be valid with user id" do
        expect(user_pass).to be_valid
      end
    end

  end

  describe "Responsiveness" do
    it {should respond_to(:id)}
    it {should respond_to(:user_id)}
    it {should respond_to(:name)}
    it {should respond_to(:user_team_id)}
  end

  describe "instance methods" do
    describe "#team_name" do
      context "when user has team" do
        before do
          user.user_team = user_team
          user.save!
        end

        subject { user.team_name }

        it { is_expected.to eq user_team.name }
      end

      context "when user dont have team" do
        it "will not save" do
          user.user_team = nil
          expect(user).to_not be_valid
        end
      end
    end

    describe "#current_work_log" do
      let!(:operator) { FactoryGirl.create(:operator_with_user_work_log) }
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, work_start: Time.zone.now, work_end: nil, user: operator) }

      it "should return the first work log with no work end" do
        expect(operator.current_work_log.id).to eq(user_work_log.id)
      end

      it "should return nil" do
        expect(user.current_work_log).to be nil
      end
    end

    describe "#current_task_log" do
      let!(:operator) { FactoryGirl.create(:operator_with_user_work_log) }

      subject { operator.current_task_log }

      before(:each) do
        operator.user_work_logs.destroy_all
        operator.user_task_logs.destroy_all
      end

      context "when there is a current work log" do
        let(:user_work_log) { FactoryGirl.build(:user_work_log, user_id: operator.id) }

        before do
          user_work_log.work_start = Time.current - 5.minutes
          user_work_log.work_end = nil
          user_work_log.save!
        end

        context "when there is a unended task log in the current work log" do
          let!(:main_category) { FactoryGirl.create(:main_category, en_name: DefaultProperties::MainCategories::WORK, ja_name: DefaultProperties::MainCategories::WORK) }
          let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category, en_name: "Hello", ja_name: "Hello" ) }
          let!(:game) { FactoryGirl.create(:game) }
          let(:user_task_log) { FactoryGirl.build(:user_task_log, action: sub_category, category: main_category, user: operator, game: game) }

          before do
            user_task_log.user_work_log_id = user_work_log.id
            user_task_log.task_start = Time.current
            user_task_log.task_end = nil
            user_task_log.save!
          end

          it{ is_expected.to eq(user_task_log) }
        end

        context "when there is no unended task log in the current work log" do
          it{ is_expected.to be_nil }
        end
      end

      context "when there is no current work log" do
        it{ is_expected.to be_nil }
      end
    end

    describe "destroy user" do
      before(:each) do
        @id = user.id
        expect(User.exists?(@id)).to be true
      end

      it "should mark deleted at user" do
        User.destroy(@id)
        expect(User.with_deleted.exists?(@id)).to be true
      end

    end

    describe "#timezone_enum" do
      it "should return array of timezone and country" do
        expect(user.timezone_enum).to eq(Timezone::SELECTED_TIMEZONE.map{|name, zone| [zone.to_s, name]})
      end
    end

    describe "#locale_enum" do
      it "should return array of timezone and country" do
        expect(user.locale_enum).to eq([[I18n.t("labels.en"), Locale::ENGLISH], [I18n.t("labels.ja"), Locale::JAPANESE]])
      end
    end

    describe "#update_one_attribute!" do
      it "should display false" do
        expect(user.update_one_attribute!(:name, nil)).to be false
      end

      it "should display true" do
        expect(user.update_one_attribute!(:name, "Some User")).to be true
        expect(User.find(user.id).name).to eq("Some User")
      end
    end

  end


  describe "class methods" do
    describe "#self.authenticate" do
      before do
        User.where(user_id: "card_system").update_all(user_id: "wrong_turn")
        user.update_column(:user_id, "user_id")
      end

      context "when login_id does not exists" do
        subject { User.authenticate("card_system", "password") }

        it { should be_nil}
      end
    end

    describe "#self.valid_attribute?" do
      it "should display false" do
        expect(User.valid_attribute?(:name, nil)).to be false
      end

      it "should display true" do
        expect(User.valid_attribute?(:name, "Some User")).to be true
      end
    end
  end
end
