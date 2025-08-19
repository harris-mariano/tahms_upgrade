class Api::UserWorkLogsController < ApplicationController
  include ApplicationHelper
  include UserLoggable

  skip_before_filter :authorize_action!, only: :current
  before_action :set_paper_trail_whodunnit

  def current
    @user_work_log = current_work_log

    render json: { user_work_log: @user_work_log, average_work: get_average_times(current_user).merge(work_log_count: x_endwork) }
  end

  def create
    log(:info, "#{'-' * 20} USERLOGLOGGERSTART #{'-' * 20}")
    log(:info, "#{Time.zone.now} --- #{request.method} '#{request.env['PATH_INFO']}'")
    @user_work_log = UserWorkLog.new(work_start: Time.zone.now, user_id: current_user.id)
    debug_log(@user_work_log.inspect)

    log(:info, "#{Time.zone.now} --- Starting validation check")
    if @user_work_log.valid?
      debug_log(@user_work_log.inspect)
      @user_work_log.save
      debug_log(@user_work_log.inspect)

      if @user_work_log.errors.empty? && @user_work_log.valid?
        render json: @user_work_log
      else
        @user_work_log.delete

        log(:info, "#{'-' * 20} ERROROCCURED #{'-' * 20}")
        log(:debug, @user_work_log.errors.full_messages.to_sentence)
        @recorded_log_target = @user_work_log

        render json: {id: [I18n.t('messages.an_error_happened')]}, status: API::ResponseCodes::VALIDATION_FAILED
      end
    else
      render json: @user_work_log.errors, status: API::ResponseCodes::VALIDATION_FAILED
    end
    log(:info, "#{'-' * 20} USERLOGLOGGEREND #{'-' * 20}")
  end

  def end_work
    @user_work_log = UserWorkLog.includes(:user_task_logs).find(params[:id])

    if @user_work_log.work_end.nil?
      @user_work_log.work_end = Time.zone.now

      if last_task = @user_work_log.user_task_logs.where(task_end: nil).first
        render json: { user_task_logs: ["#{I18n.t('messages.task_not_yet_ended')}"] }, status: API::ResponseCodes::ASSOCIATION_UNENDED
      else
        render save_work_log
      end
    else
      render json: { id: [I18n.t('messages.action_has_already_completed', action: I18n.t('labels.work'))] }, status: API::ResponseCodes::VALIDATION_FAILED
    end
  end

  def self.policy_class
    MainPolicy
  end

  def self.permission_key
    MainController.name
  end

  private
  def user_not_authorized
    render json: { id: [I18n.t('messages.not_permitted')] }, status: API::ResponseCodes::UNAUTHORIZED
  end

  def save_work_log
    if @user_work_log.valid?
      @user_work_log.save

      if @user_work_log.errors.empty?
        {json: { user_work_log: @user_work_log, average_work: get_average_times(current_user).merge(work_log_count: x_endwork) }}
      else
        {json: @user_work_log.errors, status: API::ResponseCodes::VALIDATION_FAILED}
      end
    else
      {json: @user_work_log.errors, status: API::ResponseCodes::VALIDATION_FAILED}
    end
  end
end
