require 'spec_helper'

describe MainController, :type => :controller do
  let(:main_permission) { FactoryGirl.build(:permission, category: MainController.permission_category, key: MainController.permission_key) }
  let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [main_permission]) }
  let(:team_banana) { FactoryGirl.create(:user_team, name: "Team Banana") }
  let(:manila) { FactoryGirl.create(:branch, name: "Manila") }
  let(:user) { FactoryGirl.create(:user, user_team: team_banana, branch: manila, user_group: user_group,) }
  let(:company) { FactoryGirl.create(:company) }
  let(:game) { FactoryGirl.create(:game, company: company) }
  let(:main_category) { find_or_create(:main_category, false, en_name: DefaultProperties::MainCategories::WORK, ja_name: DefaultProperties::MainCategories::WORK) }
  let(:sub_category) { FactoryGirl.create(:sub_category, en_name: "Hello", ja_name: "Hello", main_category: main_category) }
  let(:user_work_log) { FactoryGirl.create(:user_work_log, user: user, work_end: nil) }
  let(:user_task_params) { { category_id: main_category.id, action_id: sub_category.id, game_id: game.id, task_start: (2.minutes.ago), task_end: Time.zone.now, count: 1, comment: 'test comment' } }
  let(:user_task_log) { FactoryGirl.create(:user_task_log, game_id: game.id, action_id: sub_category.id, category_id: main_category.id, user_work_log: user_work_log, user: user) }
  let(:started_work_log) { FactoryGirl.create(:user_work_log, user: user, work_start: Time.current - 2.hours, work_end: nil) }

  before :each do
    controller.class.skip_before_filter :check_user_ip
  end

  describe 'GET #new' do
    context "when user is logged in" do
      before do
        sign_in user
        get :new
      end

      subject { response }

      it { is_expected.to be_success }
      it { is_expected.to have_http_status(200) }

      describe "games available to user" do
        before :each do
          (1..10).each do |i|
            Game.create(name: "Game #{i}", company: company)
          end
          @game_ids = Game.all.collect(&:id)
        end

        context "team has no games assigned to it (i.e. need to use Boost to select games)" do
          context "user team has no set order for games" do
            it "should show default order (Rails)" do
              get :new
              expect(assigns(:game_items).values.first.collect{|x| x[:id]}).to eq @game_ids
            end

            context "there is a set order for the user's branch" do
              it "should use that order" do
                new_game_ids = @game_ids.shuffle
                Game.set_order manila.id, :branch_id, new_game_ids
                get :new
                expect(assigns(:game_items).values.first.collect{|x| x[:id]}).to eq new_game_ids
              end
            end
          end

          context "user team has a set order for games" do
            it "should use that order" do
              new_game_ids = @game_ids.shuffle
              Game.set_order team_banana.id, :user_team_id, new_game_ids
              get :new
              expect(assigns(:game_items).values.first.collect{|x| x[:id]}).to eq new_game_ids
            end
          end
        end

        context "team has games assigned to it" do
          before :each do
            banana_games     = Game.all.sample(3)
            @banana_games_id = banana_games.collect(&:id)
            team_banana.games << banana_games
          end

          context "user team has no set order for games" do
            it "should show the team's games first, then the rest in default order (Rails)" do
              get :new

              expect(assigns(:game_items).values.first.collect{|x| x[:id]}[0..2]).to eq @banana_games_id
              expect(assigns(:game_items).values.first.collect{|x| x[:id]}[3..-1]).to eq(@game_ids - @banana_games_id)
            end

            context "there is a set order for the user's branch" do
              it "should show the team's games first, then use branch's order" do
                new_game_ids = @game_ids.shuffle
                Game.set_order manila.id, :branch_id, new_game_ids
                get :new

                expect(assigns(:game_items).values.first.collect{|x| x[:id]}[0..2]).to eq @banana_games_id
                expect(assigns(:game_items).values.first.collect{|x| x[:id]}[3..-1]).to eq(new_game_ids - @banana_games_id)
              end
            end
          end

          context "user team has a set order for games" do
            it "should use that order, then show the rest in default order" do
              new_banana_game_ids = @banana_games_id.shuffle
              Game.set_order team_banana.id, :user_team_id, new_banana_game_ids
              get :new
              expect(assigns(:game_items).values.first.collect{|x| x[:id]}[0..2]).to eq new_banana_game_ids
              expect(assigns(:game_items).values.first.collect{|x| x[:id]}[3..-1]).to eq(@game_ids - new_banana_game_ids)
            end

          end
        end
      end

      describe "actions available to user" do
        before :each do
          (1..10).each do |i|
            SubCategory.create(en_name: "action #{i}", ja_name: "action #{i}", main_category: main_category)
          end
          @action_ids = SubCategory.all.collect(&:id)
        end

        context "branch has no set order for actions" do
          it "should show Rails default order" do
            get :new
            expect(assigns(:action_items).values.first.collect{|x| x[:id]}).to eq @action_ids
          end

          context "there is a default branch order set" do
            it "should use that default order" do
              new_action_ids = @action_ids.shuffle
              SubCategory.set_order nil, :branch_id, new_action_ids
              get :new
              expect(assigns(:action_items).values.first.collect{|x| x[:id]}).to eq new_action_ids
            end
          end
        end

        context "branch has a set order for actions" do
          it "should show that order" do
            new_action_ids = @action_ids.shuffle
            SubCategory.set_order manila.id, :branch_id, new_action_ids
            get :new
            expect(assigns(:action_items).values.first.collect{|x| x[:id]}).to eq new_action_ids
          end
        end
      end
    end

    context "when no user is logged in" do
      before do
        sign_in nil
        get :new
      end

      subject { response }

      it { is_expected.to_not be_success }
      it { is_expected.to redirect_to(new_user_session_path) }
    end
  end
end
