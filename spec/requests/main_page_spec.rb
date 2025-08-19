require 'spec_helper'

describe 'main page', :type => :feature do
  let(:main_permission) { FactoryGirl.build(:permission, category: MainController.permission_category, key: MainController.permission_key) }
  let(:user_group) { FactoryGirl.create(:user_group, name: "Group#{Time.current}", permissions: [main_permission]) }

  before(:each) do
    @user = FactoryGirl.create(:user, name: 'user', password: 'password', user_id: 'user', user_group: user_group)
    @game = FactoryGirl.create(:game, name: 'Good Game', company: FactoryGirl.create(:company, name: 'Big Company'))
    @action = FactoryGirl.create(:sub_category, en_name: 'send email', main_category: FactoryGirl.create(:main_category))
  end

  it 'hides/shows current day task log', :js => true do
    work_log = FactoryGirl.create(:user_work_log, work_start: (5.hours.ago), user_id: @user.id, work_end: nil)

    i = 5
    (0..4).each do |x|
      UserTaskLog.create(
          task_start: ((i*2)+1).minute.ago,
          task_end: (i*2).minute.ago,
          comment: "test comment#{x}",
          count: 1,
          user_work_log: work_log,
          user_id: @user.id,
          game_id: @game.id,
          action_id: @action.id,
          category_id: @action.main_category_id
           )
      i+=1
    end

    visit new_user_session_path
    fill_in 'user_user_id', with: @user.user_id
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')

    expect(page.current_path).to eq root_path
    expect(find_button('End Work').visible?).to eq true

    page.find("#user-task-logs-history-toggle").click
    expect(find('#user-task-logs-history-table').visible?).to eq true

    within('#user-task-logs-history-body') do
      expect(page).to have_xpath(".//tr", count: 5)
    end
  end

  it 'has link to user task logs', js: true do
    visit  new_user_session_path
    fill_in 'User ID', with: @user.user_id
    fill_in 'Password', with: 'password'
    click_button I18n.t('labels.log_in')

    expect(page.current_path).to eq root_path
    expect(page).to have_content("#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}")
  end
end
