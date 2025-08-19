# FIXME: I18n translations
class UserTaskLogsController < ApplicationController
  before_filter :set_tasklog_history
  skip_before_filter :check_action, only: :current

  def index
    @categories = MainCategory.order(:id).includes(:sub_categories)
    @games = Game.order(:name).includes(:company)
  end

  def update
    @task = UserTaskLog.find(params[:id])
    respond_to do |format|
      if @task.update_attributes(task_comment_params)
        format.html { redirect_to :index, notice: 'Task comment updated.'}
        format.json { head :no_content }
      else
        format.html { render action: 'edit' }
        format.json { render json: @task.error, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    task = UserTaskLog.find(params[:id])
    task.delete

    unless request.xhr?
      if task.deleted?
        flash[:notice] = "Task has been deleted."
      else
        flash[:alert] = "Task cannot be deleted. Please try again"
      end
    end

    redirect_to rails_admin.current_work_status_path if params[:from_current_work]
  end

  def self.i18n_key
    'activerecord.models.user_task_log.other'
  end


  private

  def set_tasklog_history
    date_format   = I18n.t('admin.misc.filter_date_format_strftime')
    params[:from] = Date.current.strftime(date_format) if (Date.strptime(params[:from], date_format) rescue nil).nil?
    params[:to]   = Date.current.strftime(date_format) if (Date.strptime(params[:to], date_format) rescue nil).nil?

    from_time  = Date.strptime(params[:from], date_format).in_time_zone.beginning_of_day
    to_time    = Date.strptime(params[:to], date_format).in_time_zone.end_of_day
    date_cond  = UserTaskLog.between_condition(from_time, to_time)

    @task_logs = current_user.user_task_logs.where(filter_parameter).where(date_cond).where.not(task_end: nil).includes([:game, :category, :action]).order("task_end DESC").paginate(page: params[:page], per_page: Pagination::TASK_LOGS)
  end

  def filter_parameter
    conditions    = {}
    [:category_id, :action_id, :game_id, :user_id].each{|item| conditions[item.to_sym] = params[item.to_sym] unless params[item.to_sym].blank? || params[item.to_sym].to_s == "0" }

    conditions
  end

  def task_comment_params
    params.require(:user_task_log).permit(:comment)
  end
end
