require 'rails_helper'

describe UserWorkLog, :type => :model do

  describe "Active Record Associations" do
    it { is_expected.to belong_to :user }
    it { should belong_to(:added_by).class_name('User').with_foreign_key('added_by_id') }
    it { should belong_to(:updated_by).class_name('User').with_foreign_key('updated_by_id') }
    it { is_expected.to have_many :user_task_logs }
    it { is_expected.to have_one(:user_team).through(:user) }
    it { is_expected.to validate_presence_of :user }
    it { is_expected.to validate_presence_of :work_start }

    context "validation #no_active_task_log" do
      let!(:user) { FactoryGirl.create(:user) }

      before(:each) do
        user.user_work_logs.destroy_all
        user.user_task_logs.destroy_all
      end

      describe "work end present" do
        let!(:game) { FactoryGirl.create(:game) }
        let!(:main_category) { FactoryGirl.create(:main_category) }
        let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 5.minutes, work_end: nil) }
        let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, game: game, task_start: user_work_log.work_start + 1.minutes, task_end: nil) }

        it "should not be valid" do
          new_task = FactoryGirl.build(:user_task_log, user: user, task_start: 2.minutes.ago, task_end: nil, user_work_log: user_work_log,
          action: sub_category, category: main_category, sub_category: sub_category, game: game)
          expect(new_task).not_to be_valid

        end

        it "should add error" do
          expect{FactoryGirl.create(:user_task_log, user: user, task_start: 2.minutes.ago, task_end: nil, user_work_log: user_work_log,
          action: sub_category, category: main_category, sub_category: sub_category, game: game)}.to raise_error(ActiveRecord::RecordInvalid)
        end
      end

      describe "work end not present" do
        let!(:user) { FactoryGirl.create(:user) }
        let!(:game) { FactoryGirl.create(:game) }
        let!(:main_category) { FactoryGirl.create(:main_category) }
        let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }

        let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                               action: sub_category, category: main_category, sub_category: sub_category, game: game) }

        it "should be valid" do
          new_task = FactoryGirl.build(:user_task_log, user: user, task_start: 2.minutes.ago, task_end: nil, user_work_log: user_work_log,
          action: sub_category, category: main_category, sub_category: sub_category, game: game)
          expect(new_task).to be_valid
        end
      end
    end

    context "validate presence of work start" do
      let!(:user) { FactoryGirl.create(:user) }
      describe "work start not present" do
        let!(:user_work_log) { FactoryGirl.build(:user_work_log, user: user, work_start: nil) }

        it "should not be valid" do
          expect(user_work_log).not_to be_valid
        end

        it "should have error" do
          user_work_log.valid?
          expect(user_work_log.errors.messages[:work_start].first).to eq(I18n.t('errors.messages.blank'))
        end
      end

      describe "work start present" do
        let!(:user_work_log) { FactoryGirl.build(:user_work_log, user: user) }

        it "should be valid" do
          expect(user_work_log).to be_valid
        end
      end
    end
  end

  describe "Responsiveness" do
    let!(:user) { FactoryGirl.create(:user) }
    let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }
    subject{user_work_log}

    it { should respond_to(:work_start) }
    it { should respond_to(:work_end) }
    it { should respond_to(:deleted_at) }
    it { should respond_to(:user) }
    it { should respond_to(:user_team) }
    it { should respond_to(:user_task_logs) }
  end

  describe "instance methods" do
    describe "#current_activity" do
      context "no task logs" do
        let!(:user) { FactoryGirl.create(:user) }
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }

        it "should return -" do
          expect(user_work_log.current_activity).to eq('-')
        end
      end

      context "with task logs" do
        let!(:user) { FactoryGirl.create(:user) }


        context "without game" do
          let!(:game) { FactoryGirl.create(:game) }
          let!(:main_category) { FactoryGirl.create(:main_category) }
          let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
          let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }
          let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, task_end: nil, user_work_log: user_work_log,
                                 action: sub_category, category: main_category, sub_category: sub_category, game: game) }

          it "should return subcategory name for game" do
            expect(user_work_log.current_activity).to eq("#{user_task_log.sub_category.name} for #{user_task_log.game.name}")
          end
        end

        context "with game" do
          let!(:main_category) { FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') }
          let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
          let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }
          let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, task_end: nil, user_work_log: user_work_log,
                                 action: sub_category, category: main_category, sub_category: sub_category, game: nil) }

           it "should return subcategory name" do
             expect(user_work_log.current_activity).to eq("#{user_task_log.sub_category.name}")
           end
        end
      end
    end

    describe "#duration" do
      let!(:user) { FactoryGirl.create(:user) }

      context "work end present" do
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

        it "should return difference between work end and start" do
          duration = user_work_log.work_end.to_i - user_work_log.work_start.to_i
          expect(user_work_log.duration).to eq(duration)
        end
      end

      context "work end not present" do
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }

        it "should return difference between current time and start" do
          duration = Time.current.to_i - user_work_log.work_start.to_i
          expect(user_work_log.duration).to eq(duration)
        end
      end
    end
  end

  describe "class methods" do

    describe "#self.existing_work_log" do
      let!(:user) { FactoryGirl.create(:user) }

      context "work end present" do
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

        it "will return nil" do
          expect(UserWorkLog.existing_work_log(user.id)).to be nil
        end
      end

      context "work end not present" do
        let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }

        it "will return record" do
          expect(UserWorkLog.existing_work_log(user.id)).to eq(user_work_log.id)
        end
      end
    end

    describe "#self.summary_select" do
      let!(:user) { FactoryGirl.create(:user) }
      let!(:game) { FactoryGirl.create(:game) }
      let!(:main_category) { FactoryGirl.create(:main_category) }
      let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
      let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }
      let!(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
                             action: sub_category, category: main_category, sub_category: sub_category, game: game) }


      context "summarize is false" do
        it "should return a record relation" do
          output = UserWorkLog.summary_select(false, "10/11/2005", "10/11/2016")
          output.each do |record|
            expect(record.summary_time).to eq(2400)
            expect(record.work_log_count).to eq(1)
            expect(record.average_time).to be_a(BigDecimal)
          end
        end
      end

      context "summarize is true" do
        it "should return a hash with details" do
          output = UserWorkLog.summary_select(true, "10/01/2016", "10/11/2016")
          expect(output).to be_a(Hash)
          expect(output[:summary_time]).to eq(2400)
          expect(output[:work_log_count]).to eq(1)
          expect(output[:average_time]).to be_a(BigDecimal)
        end
      end
    end

    describe "#self.check_for_forced_end" do
      let!(:user) { FactoryGirl.create(:user) }
      let!(:game) { FactoryGirl.create(:game) }
      let!(:main_category) { FactoryGirl.create(:main_category) }
      let!(:sub_category) { FactoryGirl.create(:sub_category, main_category: main_category) }
      let(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: work_start, work_end: nil) }

      shared_examples "should not flag work log as ended" do
        it "should not flag work log as ended" do
          expect{ subject }.to_not change{ user_work_log.forced_end }
          expect(user_work_log.forced_end).to be false
          expect(user_work_log.work_end).to be nil
        end
      end

      shared_examples "should flag work log as ended" do
        it "should flag work log as ended" do
          expect{ subject }.to change{ user_work_log.reload.forced_end }
          expect(user_work_log.reload.forced_end).to be true
          expect(user_work_log.reload.work_end).to_not be nil
        end
      end

      shared_examples "should end last task log" do
        it "should end last task log" do
          expect(user_task_log.reload.task_end).to_not be nil
        end
      end

      subject do 
        UserWorkLog.check_for_forced_end
      end

      context "User Work Log has no current task running" do

        context "User Work Log has no tasks at all" do 
          context "when 8 hours have passed" do
            let(:work_start) { (8.hours + 1.minute).ago }

            it_behaves_like "should not flag work log as ended"
          end

          context "when 3 hours have passed since 8-hour-mark" do
            let(:work_start) { (8.hours + 3.hours + 1.minute).ago }

            it_behaves_like "should flag work log as ended"
          end
        end
        
        context "User Work Log has an ended task" do
          let(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log, action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: task_start, task_end: task_end) }

          context "when task_end of last task is before 8-hour-mark" do
            let(:task_start) { 2.hours.ago }
            let(:task_end) { 1.hour.ago }

            context "when 8 hours have passed since work start" do
              let(:work_start) { (8.hours + 1.minute).ago }

              it_behaves_like "should not flag work log as ended"
            end

            context "when 3 hours have passed since the 8-hour-mark" do
              let(:work_start) { (8.hours + 3.hours + 1.minute).ago }

              it_behaves_like "should flag work log as ended"  
            end
          end

          context "when task_end of last task is after 8-hour-mark" do
            context "when 3 hours have not passed since task_end" do
              let(:work_start) { (9.hours + 1.minute).ago  }
              let(:task_start) { 2.hours.ago }
              let(:task_end) { 1.hour.ago }

              it_behaves_like "should not flag work log as ended"
            end

            context "when 3 hours have passed since task_end" do
              let(:work_start) { (11.hours + 1.minute).ago  }
              let(:task_start) { 4.hours.ago }
              let(:task_end) { 3.hours.ago }

              it_behaves_like "should flag work log as ended"  
            end
          end
        end
      end

      context "User Work Log has a current task running" do
        let(:user_task_log) { FactoryGirl.create(:user_task_log, user: user, user_work_log: user_work_log,
        action: sub_category, category: main_category, sub_category: sub_category, game: game, task_start: task_start) }

        context "when task_start of last task is before 8-hour-mark" do
          let(:task_start) { 1.hour.ago }

          context "when 8 hours have passed since work start" do 
            let(:work_start) { (8.hours + 1.minute).ago }

            it_behaves_like "should not flag work log as ended"
          end

          context "when 3 hours have passed since the 8-hour-mark" do 
            let(:work_start) { (8.hours + 3.hours + 1.minute).ago }

            it_behaves_like "should flag work log as ended"  
            it_behaves_like "should end last task log"
          end
        end

        context "when task_start of last task is after 8-hour-mark" do
          context "when 3 hours have not passed since task_start" do
            let(:work_start) { (9.hours + 1.minute).ago }
            let(:task_start) { 1.hour.ago }

            it_behaves_like "should not flag work log as ended"
          end

          context "when 3 hours have passed since task_start" do
            let(:work_start) { (11.hours + 1.minute).ago }
            let(:task_start) { (3.hours).ago }

            it_behaves_like "should flag work log as ended"
            it_behaves_like "should end last task log"
          end
        end
      end

    end
  end

  describe "delete user task log" do
    let!(:user) { FactoryGirl.create(:user) }
    let!(:user_work_log) { FactoryGirl.create(:user_work_log, user: user) }

    before(:each) do
      @id = user_work_log.id
      expect(UserWorkLog.exists?(@id)).to be true
    end

    it "destroys task log" do
      UserWorkLog.destroy(@id)
      expect(UserWorkLog.exists?(@id)).to be false
    end

  end


end
