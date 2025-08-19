class MainController < ApplicationController
  include Permissible
  include UserLogging

  layout 'application'

  def new
    @category_items   = MainCategory.all.map{|i| {text: i.name, id: i.id}}
    @main_category_id = @category_items.find{|x| x[:text] == DefaultProperties::MainCategories::WORK}[:id] rescue nil
    @game_items       = {@main_category_id => Game.arranged(current_user.branch_id, current_user.user_team_id).map{|i| {text: i.name, id: i.id}}}
    @action_items     = SubCategory.arranged(current_user.branch_id).map{|i| {text: i.name, id: i.id, main_category_id: i.main_category_id}}.group_by{|x| x[:main_category_id]}
    
    @user_work_log = current_work_log
    @user_task_log = current_task_log
    @auto_end_time = (@user_task_log.task_start || 0) + Setting.auto_end_time.to_i.seconds

    respond_to do |format|
      format.html
      format.js
    end
  end

  def self.i18n_key
    "labels.home"
  end
end
