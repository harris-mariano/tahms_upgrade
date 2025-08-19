require 'rails_helper'

describe UserTaskLog, :type => :model do

  let!(:user) { FactoryGirl.create(:user) }
  let!(:game) { FactoryGirl.create(:game) }
  let!(:main_category) { FactoryGirl.create(:main_category) }
  let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }

  describe "Active Record Associations and Validations" do
    let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }
    let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                           action: sub_category, category: main_category, sub_category: sub_category, game: game) }

    it { is_expected.to belong_to :user_work_log }
    it { is_expected.to belong_to :user }
    it { should belong_to(:added_by).class_name('User').with_foreign_key('added_by_id') }
    it { should belong_to(:updated_by).class_name('User').with_foreign_key('updated_by_id') }
    it { is_expected.to belong_to :game }
    it { is_expected.to belong_to(:action).class_name("SubCategory").with_foreign_key('action_id') }
    it { is_expected.to belong_to(:category).class_name("MainCategory").with_foreign_key('category_id') }
    it { is_expected.to belong_to(:sub_category).with_foreign_key('action_id') }
    it { is_expected.to have_one(:user_team).through(:user) }
    it { is_expected.to have_one(:company).through(:game) }

    it { is_expected.to validate_presence_of :user }
    it { is_expected.to validate_presence_of :category }
    it { is_expected.to validate_presence_of :action }
    it { is_expected.to validate_presence_of :task_start }
    it { is_expected.to validate_presence_of :user_work_log }

    describe "validation errors" do
      context "when user does matches user from work" do
        before do
          user_task_log.user = user_work_log.user
          user_task_log.valid?
        end

        subject{ user_task_log.errors.keys }

        it { is_expected.not_to include(:user) }
      end
      context "when user does not match user from work" do
        before do
          user_task_log.user = User.new
          user_task_log.valid?
        end

        subject{ user_task_log.errors.keys }

        it { is_expected.to include(:user) }
      end
    end

    context "if task has ended" do
      subject{user_task_log}

      before(:each) do
        allow(subject).to receive(:has_ended?).and_return(true)
      end

      it { is_expected.to validate_presence_of(:action) }
      it { is_expected.to validate_presence_of(:count) }
      it { is_expected.to validate_numericality_of(:count).is_greater_than(0) }
    end

    context "if task is work category" do
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game) }

      subject{user_task_log}

      before(:each) do
        allow(subject).to receive(:is_task_work_category?).and_return(true)
      end

      it { is_expected.to validate_presence_of(:game) }
    end
  end

  describe "Responsiveness" do
    let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }
    let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                           action: sub_category, category: main_category, sub_category: sub_category, game: game) }

    subject{user_task_log}

    it { should respond_to(:user) }
    it { should respond_to(:user_work_log) }
    it { should respond_to(:sub_category) }
    it { should respond_to(:game) }
    it { should respond_to(:action) }
    it { should respond_to(:category) }
    it { should respond_to(:task_start) }
    it { should respond_to(:task_end) }
    it { should respond_to(:deleted_at) }
    it { should respond_to(:count) }
    it { should respond_to(:comment) }
    it { should respond_to(:user_team) }
    it { should respond_to(:company) }
  end

  describe "instance methods" do
    describe "#within_bounds_of_work" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

      context "within bounds of work" do
        it "should be valid" do
          valid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                               action: sub_category, category: main_category, sub_category: sub_category, game: game)
          expect(valid_task).to be_valid
        end
      end

      context "outside bounds of work" do
        it "should not be valid" do
          wrong_work_start = FactoryGirl.build(:user_task_log, task_start: user_work_log.work_start - 30.minutes, user: user, user_work_log: user_work_log,
                               action: sub_category, category: main_category, sub_category: sub_category, game: game)
          wrong_work_end = FactoryGirl.build(:user_task_log, task_end: user_work_log.work_end + 30.minutes, user: user, user_work_log: user_work_log,
                               action: sub_category, category: main_category, sub_category: sub_category, game: game)

          expect(wrong_work_start).not_to be_valid
          expect(wrong_work_end).not_to be_valid
          expect(wrong_work_end.errors.messages[:task_end].first).to eq("is not within work time.")
          expect(wrong_work_start.errors.messages[:task_start].first).to eq("is not within work time.")
        end
      end
    end

    describe "#count_rule" do
      let!(:main_category_2) { FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') }
      let!(:sub_category_2) { FactoryGirl.create(:sub_category, main_category: main_category_2, en_name: 'Game Session', ja_name: 'Game Session') }
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

      it "should not be valid" do
        invalid_task = FactoryGirl.build(:user_task_log, count: 2, user: user, user_work_log: user_work_log,
                             action: sub_category_2, category: main_category_2, sub_category: sub_category_2, game: nil)
        expect(invalid_task).not_to be_valid
        expect(invalid_task.errors.messages[:count].first).to eq("is invalid")
      end

      it "should be valid" do
        valid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game)
        expect(valid_task).to be_valid
      end
    end

    describe "#category_and_action_should_match" do
      let!(:main_category_2) { FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') }
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

      it "should not be valid" do
        invalid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category_2, sub_category: sub_category, game: nil)
        expect(invalid_task).not_to be_valid
        expect(invalid_task.errors.messages[:action_id].first).to eq("does not belong to category")
      end

      it "should be valid" do
        valid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game)
        expect(valid_task).to be_valid
      end
    end

    describe "#category_and_game_should_match" do
      let!(:main_category_2) { FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') }
      let!(:sub_category_2) { FactoryGirl.create(:sub_category, main_category: main_category_2, en_name: 'Game Session', ja_name: 'Game Session') }
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

      it "should not be valid" do
        invalid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category_2, category: main_category_2, sub_category: sub_category_2, game: game)
        expect(invalid_task).not_to be_valid
        expect(invalid_task.errors.messages[:game_id].first).to eq("must be blank")
      end

      it "should be valid" do
        valid_task = FactoryGirl.build(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game)
        expect(valid_task).to be_valid
      end
    end

    describe "#has_task_ended?" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

      subject { user_task_log.has_task_ended? }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      context "user has unended task" do
        it { is_expected.to be true}
      end

      context "user has no unended task" do
        before { user_task_log.update_attribute(:task_end, nil)}

        it { is_expected.to be false}
      end
    end

    describe "#does_not_has_task_ended?" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      subject { user_task_log.does_not_has_task_ended? }

      context "task end is nil" do
        before { user_task_log.update_attribute(:task_end, nil)}

        it { is_expected.to be true }
      end

      context "task end is not nil" do
        before { user_task_log.update_attribute(:task_end, Time.current)}

        it { is_expected.to be false }
      end
    end

    describe "#is_task_work_category" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: action, category: category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      subject { user_task_log.is_task_work_category? }

      [
        DefaultProperties::MainCategories::ETC,
        DefaultProperties::MainCategories::WORK,
        DefaultProperties::MainCategories::REST
      ].each do |category_name|
        context "when category is #{category_name}" do
          let(:category) { MainCategory.where(en_name: category_name).first || FactoryGirl.create(:main_category, en_name: category_name, ja_name: category_name) }
          let(:action) { category.sub_categories.first || FactoryGirl.create(:sub_category, en_name: "#{category_name} #{Time.current.to_i}", ja_name: "#{category_name} #{Time.current.to_i}", main_category_id: category.id)}
          let(:game) { category_name == DefaultProperties::MainCategories::WORK ? (Game.first || FactoryGirl.create(:game, name: category_name)) : nil }

          it { is_expected.to be (category_name == DefaultProperties::MainCategories::WORK) }
        end
      end
    end

    describe "#duration" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      subject { user_task_log.duration }

      context "task end is nil" do
        before { user_task_log.update_attribute(:task_end, nil ) }

        it { is_expected.to eq(Time.current.to_i - user_task_log.task_start.to_i) }
      end

      context "task end is not nil" do
        it { is_expected.to eq(user_task_log.task_end.to_i - user_task_log.task_start.to_i) }
      end
    end

    describe "#duration_within_parameters" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      context "task end less than task start" do
        let!(:user_task_log) { FactoryGirl.build(:user_task_log, task_end: 2.days.ago, task_start: Time.zone.now, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game) }

        it "should return 0..1" do
          expect(user_task_log.duration_within_parameters(5.days.ago.to_i..Time.zone.now.to_i)).to eq(0..1)
        end
      end

      context "task end not less than task start" do
        let!(:user_task_log) { FactoryGirl.build(:user_task_log, task_end: nil, task_start: nil, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game) }

        it "should return time range" do
          expect(user_task_log.duration_within_parameters(5.days.ago.to_i..1.day.ago.to_i)).to eq(5.days.ago.to_i..1.day.ago.to_i)
        end
      end

      context "task end greater than task start" do
        let!(:user_task_log) { FactoryGirl.build(:user_task_log, task_end: Time.zone.now, task_start: 2.days.ago, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game) }

        it "should return intersection between two ranges" do
          expect(user_task_log.duration_within_parameters(5.days.ago.to_i..Time.zone.now.to_i)).to eq(2.days.ago.to_i..Time.zone.now.to_i)
        end
      end
    end


    describe "#current_activity" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }

      context "game is not nil" do
        let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

        it "should return subcategory name for game name" do
          expect(user_task_log.current_activity).to eq("#{sub_category.name} for #{game.name}")
        end
      end

      context "game is nil" do
        let!(:main_category_2) { FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') }
        let!(:sub_category_2) { FactoryGirl.create(:sub_category, main_category: main_category_2, en_name: 'Game Session', ja_name: 'Game Session') }

        let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category_2, sub_category: sub_category_2, game: nil, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

        it "should return subcategory name" do
           expect(user_task_log.current_activity).to eq("#{sub_category_2.name}")
        end
      end
    end
  end

  describe "class methods" do

    describe "#self.check_exceeded_time_tasks" do
      let(:current_user) { User.first || User.create( user.attributes ) }
      let(:user_work_log) { UserWorkLog.new(user: current_user, work_start: Time.current - 5.minutes - Setting.auto_end_time.to_i.seconds, work_end: nil) }
      let(:user_task_log) { UserTaskLog.new(user: current_user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: nil) }

      before(:each) do
        current_user.user_work_logs.destroy_all
        current_user.user_task_logs.destroy_all

        user_work_log.save
        user_task_log.save
      end

      it "returns all task logs that exceed time limit and are still not ended" do
        expect(UserTaskLog.check_exceeded_time_tasks).to include(user_task_log)
      end
    end

    describe "#self.work_invalidated" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                           action: sub_category, category: main_category, sub_category: sub_category, game: game) }

      context "work invalidated is false" do
        it "should return record relation with task log" do
          date_cond = UserWorkLog.between_condition(5.days.ago, Time.zone.now)
          output = UserTaskLog.joins(:user, :user_work_log).where(date_cond).work_invalidated(false)
          expect(output.count).to eq(1)
          output.each do |record|
            expect(record).to eq(user_task_log)
          end
        end
      end

      context "work invalidated is true" do
        it "should return empty record relation" do
          date_cond = UserWorkLog.between_condition(5.days.ago, Time.zone.now)
          expect(UserTaskLog.joins(:user, :user_work_log).where(date_cond).work_invalidated(true).count).to eq(0)
        end
      end

    end

    describe "#self.to_csv" do
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                           action: sub_category, category: main_category, sub_category: sub_category, game: game) }

      it "should return csv array of values" do
        schema = {:methods=>[:user_team_id, :task_duration], :only=>[:user_id, :category_id, :action_id, :game_id, :comment, :count]}
        objects = UserTaskLog.all
        csv_options = {"encoding_to"=>"Shift_JIS"}

        expect(RailsAdmin::CSVConverter.new(objects, schema).to_csv(csv_options)[0]).to be true
        expect(RailsAdmin::CSVConverter.new(objects, schema).to_csv(csv_options)[1]).to eq("UTF-8")
        [user_task_log.user.name, user_task_log.category.name, user_task_log.action.name, user_task_log.game.name, user_task_log.comment].each do |item|
          expect(RailsAdmin::CSVConverter.new(objects, schema).to_csv(csv_options)[2]).to include(item.to_s)
        end
      end
    end

  end

  describe "destroy user task log" do
    let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
    let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: user_work_log.work_start + 2.minutes) }

    it "will mark deleted at of user_task_log" do
      @id = user_task_log.id
      UserTaskLog.destroy(@id)
      expect(UserTaskLog.with_deleted.exists?(@id)).to be true
    end

  end

end
