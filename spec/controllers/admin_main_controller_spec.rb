require 'spec_helper'

describe RailsAdmin::MainController, :type => :controller do
  let(:team_banana) { FactoryGirl.build(:user_team, name: "Team Banana #{Time.current.to_i}") }
  let(:team_apple) { FactoryGirl.create(:user_team, name: "Team Apple #{Time.current.to_i}") }
  let(:japan_branch) { FactoryGirl.create(:branch, name: "Japan #{Time.current.to_i}") }
  let(:manila_branch) { FactoryGirl.create(:branch, name: "Manila #{Time.current.to_i}") }
  let(:operator) { FactoryGirl.create(:operator, user_team: team_banana, branch: japan_branch) }
  let(:administrator) { FactoryGirl.create(:administrator, user_team: team_banana, branch: japan_branch, is_permanent: true) }
  let!(:manila_operator) { FactoryGirl.create(:operator, name: 'operator 2', user_id: 'operator2', user_team: team_banana, branch: manila_branch) }
  let(:dates_used) { { from: 3.days.ago, to: DateTime.now } }
  let(:common_request_params){
    {
      submitted: "1",
      from: dates_used[:from].strftime(I18n.t('admin.misc.filter_date_format_strftime')),
      to: dates_used[:to].strftime(I18n.t('admin.misc.filter_date_format_strftime')),
    }
  }

  let(:main_permission) { FactoryGirl.build(:permission) }
  let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [main_permission]) }
  let(:user) { FactoryGirl.create(:user, user_group: user_group,) }

  context "new" do
    before :each do
      sign_in user
      @routes = RailsAdmin::Engine.routes
      controller.class.skip_before_filter :check_user_ip
    end

    describe "GET #index" do
      context "checking user permission" do
        it "redirects to permitted page if not permitted" do
          get :index, model_name: "branch"
          expect(response).to redirect_to('/admin/company')
          expect(flash[:error]).to match(/You are not authorized to perform this action.*/)
        end
      end
    end
  end

  context "existing" do

    before :each do
      create_logs operator
      sign_in administrator
      @routes = RailsAdmin::Engine.routes
      controller.class.skip_before_filter :check_user_ip
    end

    describe "GET #user_today_status" do
      context "scope is team" do
        it "show the percentage data for teams' work times" do
          post :user_today_status, common_request_params.merge({ scope: "0", chart_type: "bar", branch_id: japan_branch.id, show_no_data: "0" })

          expect(assigns(:objects)).to eq(team_banana.id=>{:name=>team_banana.name,:id=>team_banana.id,:work_time=>3600,:work_percent=>12.5,:etc_time=>3000,:etc_percent=>10.416666666666668,:rest_time=>3600,:rest_percent=>12.5,:blank_time=>18600,:blank_percent=>64.58333333333334,:no_data=>nil,:users=>{operator.id=>{:name=>"operator",:id=>operator.id,:work_time=>3600,:work_percent=>12.5,:etc_time=>3000,:etc_percent=>10.416666666666668,:rest_time=>3600,:rest_percent=>12.5,:blank_time=>18600,:blank_percent=>64.58333333333334,:no_data=>nil}}})
        end

        context "when selecting teams" do
          it "should only show data from that team" do
            get :user_today_status, common_request_params.merge({ scope: 0, chart_type: "bar", user_team_id: [team_apple.id], branch_id: japan_branch.id, show_no_data: "1" })

            expect(assigns(:objects)).to eq(team_apple.id => {:name=>team_apple.name, :id=>team_apple.id, :work_time=>0, :work_percent=>0, :etc_time=>0, :etc_percent=>0, :rest_time=>0, :rest_percent=>0, :blank_time=>0, :blank_percent=>0, :no_data=>true, :users=>{}})
          end
        end

        context "when selecting branch" do
          it "should only show data from that branch" do
            get :user_today_status, common_request_params.merge({ scope: 0, chart_type: "bar", branch_id: manila_branch.id, show_no_data: "1" })

            expect(assigns(:objects).keys).to include(*manila_branch.users.pluck(:user_team_id).uniq)
          end
        end
      end

      context "scope is user" do
        it "show the percentage data for users' work times" do
          get :user_today_status, common_request_params.merge({ scope: 1, chart_type: "bar", user_id: [operator.id] })

          expect(assigns(:objects).keys).to eq([operator.id])
        end

        context "when selecting users" do
          it "should only show data from that user" do
            get :user_today_status, common_request_params.merge({ scope: 1, chart_type: "bar", user_id: [administrator.id], show_no_data: "1" })

            expect(assigns(:objects).keys).to eq([administrator.id])
          end
        end
      end
    end

    describe "GET #accomplishment_statistics" do
      it "show accomplishment data for the selected users" do
        get :accomplishment_statistics, common_request_params.merge({ team_id: 0, user_id: 0 })
        matcher = "[{\"summary_time\":28800,\"average_time\":\"28800.0\",\"count\":1,\"type\":0,\"key\":\"TOTAL LOGIN TIME\"},{\"summary_time\":3600,\"average_time\":\"3600.0\",\"count\":\"-\",\"type\":0,\"key\":\"WORK\"},{\"summary_time\":3000,\"average_time\":\"3000.0\",\"count\":\"-\",\"type\":0,\"key\":\"ETC\"},{\"summary_time\":3600,\"average_time\":\"3600.0\",\"count\":\"-\",\"type\":0,\"key\":\"REST\"},{\"summary_time\":18600,\"average_time\":18600,\"count\":\"-\",\"type\":0,\"key\":\"BLANK TIME\"}]"
        expect(assigns(:objects)[0].to_json).to match(/#{matcher}/)
      end

      context "when selecting teams" do
        it "should only show data from that team" do
          get :accomplishment_statistics, common_request_params.merge({ team_id: team_apple.id, user_id: 0 })
          matcher = [{"summary_time"=>nil, "average_time"=>nil, "count"=>0, "type"=>0, "key"=>"TOTAL LOGIN TIME"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"WORK"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"ETC"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"REST"}, {"summary_time"=>0, "average_time"=>0, "count"=>"-", "type"=>0, "key"=>"BLANK TIME"}].to_json
          expect(assigns(:objects)[0].to_json).to match(/#{matcher}/)
        end
      end

      context "when selecting users" do
        it "should only show data from that user" do
          get :accomplishment_statistics, common_request_params.merge({ team_id: 0, user_id: administrator.id })
          matcher = [{"summary_time"=>nil, "average_time"=>nil, "count"=>0, "type"=>0, "key"=>"TOTAL LOGIN TIME"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"WORK"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"ETC"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"REST"}, {"summary_time"=>0, "average_time"=>0, "count"=>"-", "type"=>0, "key"=>"BLANK TIME"}].to_json
          expect(assigns(:objects)[0].to_json).to match(/#{matcher}/)
        end
      end

      context "when selecting branch" do
        it "should only show data from that branch" do
          get :accomplishment_statistics, common_request_params.merge({ team_id: 0, user_id: 0, branch_id: manila_branch.id })
          matcher = [{"summary_time"=>nil, "average_time"=>nil, "count"=>0, "type"=>0, "key"=>"TOTAL LOGIN TIME"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"WORK"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"ETC"}, {"summary_time"=>nil, "average_time"=>nil, "count"=>"-", "type"=>0, "key"=>"REST"}, {"summary_time"=>0, "average_time"=>0, "count"=>"-", "type"=>0, "key"=>"BLANK TIME"}].to_json
          expect(assigns(:objects)[0].to_json).to match(/#{matcher}/)
        end
      end
    end

    describe "GET #game_statistics" do
      it "show game statistics data" do
        get :game_statistics, common_request_params.merge({ company_id: "", team_id: "0", user_id: "0", action_id: SubCategory.all.collect{|s| s.id} })

        expect(assigns(:objects_hashes)).to be_kind_of(Hash)
      end

      context "when selecting teams" do
        it "should only show data from that team" do
          get :game_statistics, common_request_params.merge({ company_id: "", team_id: team_apple.id.to_s, user_id: "0", action_id: SubCategory.all.collect{|s| s.id} })
          expect(assigns(:objects_hashes)).to eq Hash.new
        end
      end

      context "when selecting users" do
        it "should only show data from that user" do
          get :game_statistics, common_request_params.merge({ company_id: "", team_id: "0", user_id: administrator.id.to_s, action_id: SubCategory.all.collect{|s| s.id} })
          expect(assigns(:objects_hashes)).to eq Hash.new
        end
      end

      context "when selecting branch" do
        it "should only show data from that branch" do
          get :game_statistics, common_request_params.merge({ company_id: "", team_id: "0", user_id: "0", branch_id: manila_branch.id, action_id: SubCategory.all.collect{|s| s.id} })

          expect(assigns(:objects_hashes)).to eq Hash.new
        end
      end
    end

    describe "GET #user_ranks" do
      it "shows user ranking data" do
        get :user_ranks, common_request_params.merge({branch_id: japan_branch.id, game_id: "", action_id: "", sort: "total_work_time", user_team_id: ""})

        expect(assigns(:items)).to eq [{:user_id=>operator.id, :user_name=>"operator", :total_count=>1, :average_work_time=>3600, :total_work_time=>3600, :no_data=>nil}]
      end

      context "when selecting branch" do
        it "only shows users from that branch" do
          get :user_ranks, common_request_params.merge({branch_id: manila_branch.id, game_id: "", action_id: "", sort: "total_work_time", user_team_id: ""})
          expect(assigns(:items).blank?).to be_truthy
        end
      end
    end

    describe "GET #sub_category_statistics" do
      it "show statistics per subcategory" do
        get :sub_category_statistics, common_request_params.merge(game_id: [@game.id])
        expect(assigns(:objects)).to eq [{:summary_time=>3600, :id=>@action1.id, :count=>1, :average_time=>3600, :action_name=>@action1.name}]
      end

      context "when selecting games" do
        it "show only times from that game" do
          new_game = FactoryGirl.create(:game, name: "A New Game")
          get :sub_category_statistics, common_request_params.merge(game_id: [new_game.id])
          expect(assigns(:objects)).to eq []
        end
      end

      context "when selecting branch" do
        it "shows data from that branch only" do
          get :sub_category_statistics, common_request_params.merge(branch_id: manila_branch.id)
          expect(assigns(:objects)).to eq []
        end
      end
    end

    describe "GET #current_work_status" do
      after :each do
        expect(assigns(:result)[:objects].map(&:id)).to match_array branch_users
      end

      context "by default" do
        let(:branch_users) { User.where(branch_id: administrator.branch_id).pluck(:id) }

        it "show users from current branch" do
          get :current_work_status
        end
      end

      context "branch filter is changed" do
        let(:branch_users) { User.where(branch_id: manila_branch.id).pluck(:id) }

        it "will show users from selected branch" do
          get :current_work_status, { submitted: 1, branch_id: manila_branch.id }
        end
      end
    end

    describe "GET #customer_cost_graph" do
      context "company scope" do
        it "should show cost data per company" do
          post :customer_cost_graph, common_request_params.merge(scope: "company", branch_id: japan_branch.id, user_team_id: "", game_id: Game.all.collect(&:id), action_id: SubCategory.all.collect(&:id) )

          expect(assigns(:objects_hashes).as_json).to be_kind_of(Array)
        end
      end

      context "game scope" do
        it "should show cost data per game" do
          post :customer_cost_graph, common_request_params.merge(scope: "game", branch_id: japan_branch.id, user_team_id: "", game_id: Game.all.collect(&:id), action_id: SubCategory.all.collect(&:id) )

          expect(assigns(:objects_hashes).as_json).to eq [{"id"=>@game.id, "item_name"=>@game.name, "total_cost"=>"0.0", "total_count"=>1, "total_duration"=>3600, "item_cost"=>"0.0"}]
        end
      end

      context "subcategory scope" do
        it "should show cost data per action" do
          post :customer_cost_graph, common_request_params.merge(scope: "sub_category", branch_id: japan_branch.id, user_team_id: "", game_id: Game.all.collect(&:id), action_id: SubCategory.all.collect(&:id) )

          expect(assigns(:objects_hashes).as_json).to eq [{"id"=>@action1.id, "item_name"=>@action1.name, "total_cost"=>"0.0", "total_count"=>1, "total_duration"=>3600, "item_cost"=>"0.0"}]
        end
      end
    end

    describe "GET #branch_time_graph" do
      it "shows total, average, and mean working time for each branch" do
        get :branch_time_graph, common_request_params.merge({grouping: "branch"})

        expect(assigns(:data_hash)).to eq(japan_branch.name => {:sum=>10200.0, :average=>3400.0, :median=>3600, :count=>3})
      end

      context "team grouping" do
        it "shows total, average, and mean working time for each team" do
          get :branch_time_graph, common_request_params.merge({grouping: "team"})

          expect(assigns(:data_hash)).to eq(team_banana.name => {:sum=>10200.0, :average=>3400.0, :median=>3600, :count=>3})
        end
      end
    end

    describe "GET #admin_settings" do
      before :each do
        Setting.populate_settings
      end

      context "changing the Auto End Time" do
        it "should have a default value at first" do
          expect(Setting.auto_end_time).to eq Setting::SETTINGS[:auto_end_time][:default_value].to_s #default value
        end

        it "should save the changes to the Settings database" do
          post :admin_settings, { auto_end_hours: 5, auto_end_minutes: 20 }
          expect(Setting.auto_end_time).to eq "19200"
        end
      end
    end

    describe "GET #set_order" do
      describe "Game" do
        it "should show the default order for all branches" do
          get :set_order, model_name: "game"
          expect(assigns(:objects).collect(&:id)).to eq Game.all.collect(&:id)
        end

        context "selecting a branch" do
          before :each do
            @new_order = Game.all.collect(&:id).shuffle
            Game.set_order manila_branch.id, @new_order
          end

          it "shows that branch's action order" do
            get :set_order, { model_name: "game", branch_id: manila_branch.id }
            expect(assigns(:objects).collect(&:id)).to eq @new_order
          end

          describe "clearing a branch's order" do
            it "will revert to the default Rails order (by id)" do
              get :set_order, { model_name: "game", branch_id: manila_branch.id, clear: "true" }
              expect(Game.arranged(manila_branch.id).collect(&:id)).to eq Game.all.collect(&:id)
            end
          end
        end

        context "selecting a team" do
          before :each do
            @new_order = Game.all.collect(&:id).shuffle
            team_banana.games << Game.all
            Game.set_order team_banana.id, :user_team_id, @new_order
          end

          it "shows that user_team's action order" do
            get :set_order, { model_name: "game", user_team_id: team_banana.id }
            expect(assigns(:objects).collect(&:id)).to eq @new_order
          end

          describe "clearing a user_team's order" do
            it "will revert to the default Rails order (by id)" do
              get :set_order, { model_name: "game", user_team_id: team_banana.id, clear: "true" }
              expect(Game.arranged(team_banana.id, :user_team_id).collect(&:id)).to eq Game.all.collect(&:id)
            end
          end
        end
      end

      describe "SubCategory" do
        it "should show the default order for all branches" do
          get :set_order, model_name: "sub_category"
          expect(assigns(:objects)).to eq SubCategory.all
        end

        context "selecting a branch" do
          before :each do
            @new_order = SubCategory.all.collect(&:id).shuffle
            SubCategory.set_order manila_branch.id, @new_order
          end

          it "shows that branch's action order" do
            get :set_order, { model_name: "sub_category", branch_id: manila_branch.id }
            expect(assigns(:objects).collect(&:id)).to eq @new_order
          end

          describe "clearing a branch's order" do
            it "will revert to the default Rails order (by id)" do
              get :set_order, { model_name: "sub_category", branch_id: manila_branch.id, clear: "true" }
              expect(SubCategory.arranged(manila_branch.id)).to eq SubCategory.all
            end
          end
        end
      end
    end
  end
end
