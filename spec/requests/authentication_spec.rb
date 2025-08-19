require 'spec_helper'

describe 'user login', :type => :feature do
  before(:each) do
    @user = FactoryGirl.create(:user, is_permanent: true)
  end

  it 'should log you in when clicked with valid credentials' do
    visit new_user_session_path
    fill_in 'user_user_id', with: @user.user_id
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')

    expect(page).to have_content("#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}")
  end

  it 'should prompt alert when clicked with invalid credentials' do
    visit new_user_session_path
    fill_in 'user_user_id', with: @user.user_id
    fill_in 'user_password', with: 'invalidpassword'
    click_button I18n.t('labels.log_in')

    expect(page).to have_content('Invalid user_id or password.')
  end

  it 'should allow you to view other pages' do
    visit new_user_session_path
    fill_in 'user_user_id', with: @user.user_id
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')
  end

  it 'should not allow administrator user_id' do
    @administrator = FactoryGirl.create(:administrator, user_id: "ADMINISTRATOR" )
    visit new_user_session_path
    fill_in 'user_user_id', with: "administrator"
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')

    expect(page).to have_content('Invalid user_id or password.')
  end

end

describe 'user logout', :type => :feature do
  before(:each) do
    @user = FactoryGirl.create(:user)
  end

  it 'should log you out when clicked', js: true do
    login_with(@user.user_id, 'password')
    expect(page).to have_content("#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}")

    page.first(".dropdown-toggle").click
    sleep 1
    page.first(:xpath, "//a[@href='/users/sign_out']").click
    sleep 2
    if page.first(:css, "#logout-modal")
      page.first(:css, "#logout-modal a[href='/users/sign_out']").click
      sleep 1
    end
    expect(page).to have_content(I18n.t('labels.log_in'))
  end
end

describe 'valid user', type: :feature do

  before(:each) do
    @user = FactoryGirl.create(:user, name: 'user', password: 'password', user_id: 'user', is_permanent: true)
    @company = FactoryGirl.create(:company, name: 'game_company')
    @game = FactoryGirl.create(:game, name: 'game', company: @company )
    @action = FactoryGirl.create(:sub_category, en_name: 'send email', main_category: FactoryGirl.create(:main_category))

  end

  it 'allows to do work and task', :js => true do
    visit new_user_session_path
    fill_in 'user_user_id', with: @user.user_id
    fill_in 'user_password', with: 'password'
    click_button I18n.t('labels.log_in')

    expect(page).to have_content("#{I18n.t('project_title_no_version')} #{Version::CURRENT_VERSION}")

    click_button 'btn-work-action'
    sleep 1
    click_button 'modal-action-continue'
    expect(page).to have_content('Work started at:')
    expect(find_button('End Work').visible?).to eq true

    page.find("#user-task-logs-history-toggle").click

    page.execute_script("a = $('#s2id_user_task_log_category_id input').trigger('keydown').val('WORK').trigger('keyup')")
    sleep 2
    find('.select2-results li:first-child').click

    sleep 2
    page.execute_script("$(\"#game-team-toggle\").click()")

    page.execute_script("c = $('#s2id_user_task_log_game_id input').trigger('keydown').val('game').trigger('keyup')")
    sleep 2
    find('.select2-results li:nth-child(1)').click

    page.execute_script("b = $('#s2id_user_task_log_action_id input').trigger('keydown').val('email').trigger('keyup')")
    sleep 2
    find('.select2-results li:first-child').click

    click_button 'btn-task-action'
    sleep 3
    fill_in 'user_task_log_comment', with: 'test comment'
    sleep 5

    click_button 'btn-task-action'
    expect(UserTaskLog.count).to eq 1
    sleep 1

  end
end
