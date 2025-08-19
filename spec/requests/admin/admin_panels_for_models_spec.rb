require 'spec_helper'

describe "admin panels for models", :type => :feature do
  before(:each) do
    @operator = FactoryGirl.create(:operator, name: "operator")
    @administrator = FactoryGirl.create(:administrator, name: "admin", is_permanent: true, branch: @operator.branch)

    FactoryGirl.create(:main_category, en_name: 'WORK', ja_name: 'WORK') if MainCategory.where(en_name: "WORK").blank?
    FactoryGirl.create(:main_category, en_name: 'ETC', ja_name: 'ETC') if MainCategory.where(en_name: "ETC").blank?
    FactoryGirl.create(:main_category, en_name: 'REST', ja_name: 'REST') if MainCategory.where(en_name: "REST").blank?
    FactoryGirl.create(:sub_category, en_name: 'email making', ja_name: 'email making', main_category: MainCategory.first)  if MainCategory.where(en_name: "email making").blank?
    FactoryGirl.create(:game, name: "Game") if MainCategory.where(en_name: "game").blank?

    FactoryGirl.create(:branch, name: "Japan")
    login_with @administrator.user_id, 'password'

  end

  describe "Companies" do
    before(:each) do
      visit rails_admin_path
      click_link 'Companies'
    end

    it "should open companies list" do
      expect(page).to have_content('List of Companies')
    end

    it "should open add new company page" do
      click_link 'Add new'
      expect(page).to have_content('New Company')
    end

    describe "actions" do
      let(:target_company) { Company.last }

      before(:each) do
        click_link 'Add new'
        fill_in 'Name', with: "Example Company"
        expect{click_button 'Save'}.to change(Company, :count).by(1)
      end
      it "should show company" do
        page.find(:xpath, "//a[@href='/admin/company/#{target_company.id}']").click
        expect(page).to have_content('Example Company')
      end
      it "should add new company" do
        click_link 'Add new'
        fill_in 'Name', with: "Another Company"
        expect{click_button 'Save'}.to change(Company, :count).by(1)
      end
      it "should be able to delete company" do
        page.find(:xpath, "//a[@href='/admin/company/#{target_company.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(Company, :count).by(-1)
      end
      it "should be able to edit company" do
        page.find(:xpath, "//a[@href='/admin/company/#{target_company.id}/edit']").click
        fill_in 'Name', with: "New Company"
        click_button 'Save'
        expect(page).to have_content "Company successfully updated"
        target_company.reload
        expect(target_company.name).to eq "New Company"
      end
    end
  end

  describe "Games" do
    before(:each) do
      visit rails_admin_path
      click_link 'Games'
    end
    it "should open games list" do
      expect(page).to have_content('List of Games')
    end
    it "should open add new game page" do
      click_link 'Add new'
      expect(page).to have_content('New Game')
    end
    describe "actions" do
      let(:target_game) { Game.last }

      before(:each) do
        click_link 'Add new'
        fill_in 'Name', with: "Example Game"
        expect{click_button 'Save'}.to change(Game, :count).by(1)
      end
      it "should show game" do
        page.find(:xpath, "//a[@href='/admin/game/#{target_game.id}']").click
        expect(page).to have_content('Example Game')
      end
      it "should add new game" do
        click_link 'Add new'
        fill_in 'Name', with: "Another Game"
        expect{click_button 'Save'}.to change(Game, :count).by(1)
      end
      it "should be able to delete game" do
        page.find(:xpath, "//a[@href='/admin/game/#{target_game.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(Game, :count).by(-1)
      end
      it "should be able to edit game" do
        page.find(:xpath, "//a[@href='/admin/game/#{target_game.id}/edit']").click
        fill_in 'Name', with: "New Game"
        click_button 'Save'
        expect(page).to have_content "Game successfully updated"
        target_game.reload
        expect(target_game.name).to eq "New Game"
      end
    end
  end

  describe "Main categories" do
    before(:each) do
      visit rails_admin_path
      click_link I18n.t('activerecord.models.main_category.other')
    end
    it "should open Main categories list" do
      expect(page).to have_content("List of #{I18n.t('activerecord.models.main_category.other')}")
      expect(page).to have_content('WORK')
      expect(page).to have_content('ETC')
      expect(page).to have_content('REST')
    end
    describe "actions" do
      it "should show category" do
        page.find(:xpath, "//a[@href='/admin/main_category/#{MainCategory.first.id}']").click
        expect(page).to have_content('WORK')
      end
    end
  end

  describe "Sub categories" do
    before(:each) do
      visit rails_admin_path
      click_link I18n.t('activerecord.models.sub_category.other')
    end
    it "should open sub categories list" do
      expect(page).to have_content("List of #{I18n.t('activerecord.models.sub_category.other')}")
    end
    it "should open add new sub category page" do
      click_link 'Add new'
      expect(page).to have_content("New #{I18n.t('activerecord.models.sub_category.one')}")
    end
    describe "actions" do
      let(:target_action) { SubCategory.last }
      before(:each) do
        click_link 'Add new'
        fill_in 'sub_category_en_name', with: "Check Email"
        fill_in 'sub_category_ja_name', with: "Check Email"
        select 'WORK', from: 'sub_category_main_category_id'
        expect{click_button 'Save'}.to change(SubCategory, :count).by(1)
      end
      it "should show sub category" do
        page.find(:xpath, "//a[@href='/admin/sub_category/#{target_action.id}']").click
        expect(page).to have_content('Check Email')
      end
      it "should add new sub category" do
        click_link 'Add new'
        fill_in 'sub_category_en_name', with: "Answer things"
        fill_in 'sub_category_ja_name', with: "Answer things"
        select 'WORK', from: 'sub_category_main_category_id'
        expect{click_button 'Save'}.to change(SubCategory, :count).by(1)
      end
      it "should be able to delete sub category" do
        page.find(:xpath, "//a[@href='/admin/sub_category/#{target_action.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(SubCategory, :count).by(-1)
      end
      it "should be able to edit sub category" do
        page.find(:xpath, "//a[@href='/admin/sub_category/#{target_action.id}/edit']").click
        fill_in 'sub_category_en_name', with: "Check More Emails"
        fill_in 'sub_category_ja_name', with: "Check More Emails"
        click_button 'Save'
        expect(page).to have_content("#{I18n.t('activerecord.models.sub_category.one')} successfully updated")
        target_action.reload
        expect(target_action.name).to eq "Check More Emails"
      end
    end
  end

  describe "Users" do
    before(:each) do
      visit rails_admin_path
      click_link 'Users'
    end

    it "should open users list" do
      expect(page).to have_content('List of Users')
    end

    it "should open add new user page" do
      click_link 'Add new'
      expect(page).to have_content('New User')
    end

    describe "actions" do
      before(:each) do
        click_link 'Add new'
        fill_in 'Name', with: "Example User"
        fill_in 'User ID', with: "exampleuser"
        select 'team a', from: 'user_user_team_id'
        select 'Japan', from: 'user_branch_id'
        select "(GMT+08:00) Asia/Manila", from: 'user_timezone'
        select "ENGLISH", from: 'user_locale'
        fill_in 'user_password', with: "secret123"
        fill_in 'user_password_confirmation', with: "secret123"
        expect{click_button 'Save'}.to change(User, :count).by(1)
      end

      it "should show user" do
        page.find(:xpath, "//a[@href='/admin/user/#{User.all.last.id}']").click
        expect(page).to have_content('Example User')
      end
      it "should add new user" do
        click_link 'Add new'
        fill_in 'Name', with: "Anotherer User"
        fill_in 'User ID', with: "anotheruser"
        select 'team a', from: 'user_user_team_id'
        select 'Japan', from: 'user_branch_id'
        select "(GMT+08:00) Asia/Manila", from: 'user_timezone'
        select "ENGLISH", from: 'user_locale'
        fill_in 'user_password', with: "secret123"
        fill_in 'user_password_confirmation', with: "secret123"
        expect{click_button 'Save'}.to change(User, :count).by(1)
      end
      it "should be able to delete user" do
        page.find(:xpath, "//a[@href='/admin/user/#{User.last.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(User, :count).by(-1)
      end
      it "should be able to edit user" do
        page.find(:xpath, "//a[@href='/admin/user/#{User.last.id}/edit']").click
        fill_in 'Name', with: "New User"
        click_button 'Save'
        expect(page).to have_content "User successfully updated"
        expect(User.last.name).to eq "New User"
      end
    end
  end

  describe "User teams" do
    before(:each) do
      visit rails_admin_path
      click_link I18n.t('activerecord.models.user_team.other')
    end

    it "should open user teams list" do
      expect(page).to have_content("List of #{I18n.t('activerecord.models.user_team.other')}")
    end

    it "should open add new user team page" do
      click_link 'Add new'
      expect(page).to have_content("New #{I18n.t('activerecord.models.user_team.one')}")
    end

    describe "actions" do
      before(:each) do
        click_link 'Add new'
        fill_in 'Name', with: "Example UserTeam"
        expect{click_button 'Save'}.to change(UserTeam, :count).by(1)
      end
      it "should show user team" do
        page.find(:xpath, "//a[@href='/admin/user_team/#{UserTeam.last.id}']").click
        expect(page).to have_content('Example UserTeam')
      end
      it "should add new user team" do
        click_link 'Add new'
        fill_in 'Name', with: "Another UserTeam"
        expect{click_button 'Save'}.to change(UserTeam, :count).by(1)
      end
      it "should be able to delete user team" do
        page.find(:xpath, "//a[@href='/admin/user_team/#{UserTeam.last.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(UserTeam, :count).by(-1)
      end
      it "should be able to edit user team" do
        page.find(:xpath, "//a[@href='/admin/user_team/#{UserTeam.last.id}/edit']").click
        fill_in 'Name', with: "New UserTeam"
        click_button 'Save'
        expect(page).to have_content "#{I18n.t('activerecord.models.user_team.one')} successfully updated"
        expect(UserTeam.last.name).to eq "New UserTeam"
      end
    end
  end

  describe "User task logs" do
    before(:each) do
      work_log = FactoryGirl.create(:user_work_log, user: @operator, work_start: (Time.current - 1.day), work_end: Time.current)
      UserTaskLog.create(user: @operator, game: Game.first, user_work_log: work_log, category: MainCategory.first, action: MainCategory.first.sub_categories.first, task_start: (work_log.work_start + 1.hour), task_end: (work_log.work_start + 1.hour + 30.minutes))
      visit rails_admin_path
      click_link I18n.t('activerecord.models.user_task_log.other')
    end

    it "should open user task logs list" do
      expect(page).to have_content("List of #{I18n.t('activerecord.models.user_task_log.other')}")
    end

    describe "actions", js: true do
      let(:target_task){ UserTaskLog.first }
      it "should show user task log" do
        page.find(:xpath, "//a[@href='/admin/user_task_log/#{target_task.id}']").click
        expect(page).to have_content('UserTaskLog #'+target_task.id.to_s)
      end

      it "should be able to delete user task log" do
        page.find(:xpath, "//a[@href='/admin/user_task_log/#{target_task.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(UserTaskLog, :count).by(-1)
      end

      it "should show date range select when exporting with unselected records", js: true do
        click_link 'Export', {href: '/admin/user_task_log/export', wait: 1000}
        expect(page).to have_content("Select Date Range")
      end

      it "should not show date range select when exporting selected records", js: true do
        check 'bulk_ids_'
        click_link 'Export', {href: '#', wait: 1000}
        expect(page).to_not have_content("Select Date Range")
      end

    end
  end

  describe "User work logs" do
    before(:each) do
      FactoryGirl.create(:user_work_log, user: @operator)
      visit rails_admin_path
      click_link I18n.t('activerecord.models.user_work_log.other')
    end

    it "should open user work logs list" do
      expect(page).to have_content("List of #{I18n.t('activerecord.models.user_work_log.other')}")
    end

    describe "actions" do
      let(:target_work){UserWorkLog.last}
      it "should show user work log" do
        page.find(:xpath, "//a[@href='/admin/user_work_log/#{target_work.id}']").click
        expect(page).to have_content('UserWorkLog #'+target_work.id.to_s)
      end

      it "should be able to delete user work log" do
        page.find(:xpath, "//a[@href='/admin/user_work_log/#{target_work.id}/delete']").click
        expect{click_button 'Yes, I\'m sure'}.to change(UserWorkLog, :count).by(-1)
      end

      it "should show date range select when exporting with unselected records", js: true do
        click_link 'Export', {href: '/admin/user_work_log/export', wait: 1000}
        expect(page).to have_content("Select Date Range")
      end

      it "should not show date range select when exporting selected records", js: true do
        check 'bulk_ids_'
        click_link 'Export', {href: '#', wait: 1000}
        expect(page).to_not have_content("Select Date Range")
      end
    end
  end
end