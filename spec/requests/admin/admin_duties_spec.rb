require 'spec_helper'

describe 'admin capabilities', :type => :feature do
  let(:operator) { FactoryGirl.create(:operator) }
  let(:administrator) { FactoryGirl.create(:administrator, is_permanent: true) }

  describe 'admin authentication' do
    it "should let an admin user log-in" do
      login_with(administrator.user_id, 'password')
      visit rails_admin_path
      expect(page).to have_content('TAHMS Admin')
    end

    it "should not let a normal user log-in" do
      login_with(operator.user_id, 'password')
      visit rails_admin_path
      expect(page).to have_http_status(401)
    end
  end

  describe "admin actions" do
    before(:each) do
      login_with administrator.user_id, 'password'
    end

    describe "dashboard pages" do
      before do
        MainCategory.destroy_all
        SubCategory.destroy_all

        [
          DefaultProperties::MainCategories::WORK,
          DefaultProperties::MainCategories::ETC,
          DefaultProperties::MainCategories::REST
        ].each do |category|
          MainCategory.find_or_create_by(en_name: category, ja_name: category)
        end

        game     = FactoryGirl.create(:game, name: "Example Game")
        action   = SubCategory.find_or_create_by(en_name: "Action", ja_name: "Action", main_category: MainCategory.first)
        work_log = FactoryGirl.create(:user_work_log, user: operator, work_start: (Time.current - 1.day), work_end: Time.current)

        UserTaskLog.create({user: operator, game: game, user_work_log: work_log, category: MainCategory.first, action: action, task_start: (work_log.work_start + 1.hour), task_end: (work_log.work_start + 1.hour + 30.minutes)})

        @task_duration = Time.at(UserTaskLog.last.task_end - UserTaskLog.last.task_start).utc
      end

      it "should show Today Work Status page" do
        visit rails_admin_path
        expect(page).to have_content('User Today Status')
      end

      it "should show graph in Today Work Status page", js: true do
        visit rails_admin_path
        expect(page).to_not have_content('No work data for team a for this date range')
      end

      it "should show Accomplishments page" do
        visit rails_admin_path
        click_link 'Accomplishments'
        expect(page).to have_content('Accomplishments')
      end

      it "should show accomplishment statistics in accomplishments page", js: true do
        visit rails_admin_path
        click_link I18n.t("admin.actions.accomplishment_statistics.menu")
        select 'All Branches', from: 'branch_id'
        click_button I18n.t('actions.refresh')
        expect(page).to have_content('TOTAL LOGIN TIME')
        expect(page).to have_content('00:30:00')
      end

      it "should show Game Stats page" do
        visit rails_admin_path
        click_link 'Game Statistics'
        expect(page).to have_content('Game Statistics')
      end

      it "should show per-game statistics in Game Statistics page", js: true do
        visit rails_admin_path
        click_link 'Game Statistics'
        select 'all Branch', from: 'branch_id'
        click_button I18n.t('actions.refresh')
        sleep 2
        expect(page).to have_content(@task_duration.strftime("%H:%M:%S"))
        expect(page).to have_link('show-all')
      end

      it "should show Action Stats page" do
        visit rails_admin_path
        click_link 'Action Statistics'
        expect(page).to have_content('Action Statistics')
      end

      it "shold show per-action statistics in Action Statistics page", js: true do
        visit rails_admin_path
        click_link 'Action Statistics'
        select 'all Branch', from: 'branch_id'
        click_button I18n.t('actions.refresh')
        expect(page).to have_content(@task_duration.strftime("%M:%S"))
        expect(page).to have_content(UserTaskLog.last.action.name)
      end

      it "should show User Ranks page" do
        visit rails_admin_path
        click_link I18n.t('admin.custom_actions.user_ranks.menu')
        expect(page).to have_content(I18n.t('admin.custom_actions.user_ranks.title'))
      end

      it "should show Work Status page" do
        visit rails_admin_path
        click_link I18n.t('admin.custom_actions.current_work_status.menu')
        expect(page).to have_content(I18n.t('admin.custom_actions.current_work_status.title'))
      end

      it "should show Customer Cost page" do
        visit rails_admin_path
        click_link I18n.t('admin.custom_actions.customer_cost_graph.menu')
        expect(page).to have_content(I18n.t('admin.custom_actions.customer_cost_graph.title'))
      end

      it "should show Branch Time page" do
        visit rails_admin_path
        click_link I18n.t('admin.custom_actions.branch_time_graph.menu')
        expect(page).to have_content(I18n.t('admin.custom_actions.branch_time_graph.title'))
      end

      it "should show admin settings page" do
        visit rails_admin_path
        click_link I18n.t('admin.custom_actions.admin_settings.menu')
        expect(page).to have_content(I18n.t('admin.custom_actions.admin_settings.title'))
      end
    end
  end
end