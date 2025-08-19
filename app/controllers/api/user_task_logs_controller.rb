class Api::UserTaskLogsController < ApplicationController
  include UserLoggable
  skip_before_filter :authorize_action!, only: :current
  before_filter :set_current_work_log
  before_filter :set_per_page_task_log, only: [:index]
  before_action :set_paper_trail_whodunnit

  def index
    main_category_id = MainCategory.where(en_name: DefaultProperties::MainCategories::WORK).pluck(:id).first
    @task_logs       = todays_task_logs.paginate(page: params[:page], per_page: params[:per_page])

    render json: {
      result: @task_logs.each{|u| u.count = nil unless u.category_id == main_category_id}.as_json(include: [:game, action: {except: [:ja_name, :en_name], methods: :name}], only: [:id, :task_start, :task_end, :user_id, :count, :comment]),
      total_count: @task_logs.total_count,
      total_pages: @task_logs.total_pages,
      current_page: params[:page],
      per_page: 5,
      editability: can_edit?(self)
    }
  end

  def current
    @user_task_log = current_task_log
    auto_end_time = (@user_task_log.task_start || 0) + Setting.auto_end_time.to_i.seconds

    render json: @user_task_log.serializable_hash.merge({"auto_end" => auto_end_time})
  end

  def end_task
    @user_task_log = @user_work_log.user_task_logs.where(id: params[:id]).last!

    if @user_task_log.task_end.nil?
      @user_task_log.category_id  = params[:user_task_log][:category_id]
      @user_task_log.task_end   = Time.zone.now
      @user_task_log.action_id  = params[:user_task_log][:action_id]
      @user_task_log.game_id    = params[:user_task_log][:game_id]
      @user_task_log.count      = params[:user_task_log][:count]
      @user_task_log.comment    = params[:user_task_log][:comment]

      if @user_task_log.valid?
        @user_task_log.save

        if @user_task_log.errors.empty? && @user_task_log.valid?
          render json: @user_task_log
        else
          @user_task_log.delete

          render json: @user_task_log.errors, status: API::ResponseCodes::VALIDATION_FAILED
        end
      else
        render json: @user_task_log.errors, status: API::ResponseCodes::VALIDATION_FAILED
      end
    else
      render json: { id: [I18n.t('messages.action_has_already_completed', action: I18n.t('labels.task'))] }, status: API::ResponseCodes::VALIDATION_FAILED
    end
  end

  def create
    if @user_work_log.id.present?
      log(:info, "#{'-' * 20} USERLOGLOGGERSTART #{'-' * 20}")
      log(:info, "#{Time.zone.now} --- #{request.method} '#{request.env['PATH_INFO']}'")
      @user_task_log = @user_work_log.user_task_logs.build(task_start: Time.zone.now, user_id: current_user.id)
      debug_log(@user_task_log.inspect)

      @user_task_log.category_id = params[:user_task_log][:category_id]
      @user_task_log.action_id = params[:user_task_log][:action_id]
      @user_task_log.game_id = params[:user_task_log][:game_id]

      debug_log(@user_task_log.inspect)
      log(:info, "#{Time.zone.now} --- Starting validation check")
      if @user_task_log.valid?
        debug_log(@user_task_log.inspect)
        @user_task_log.save
        debug_log(@user_task_log.inspect)

        if @user_task_log.errors.empty? && @user_task_log.valid?
          render json: @user_task_log
        else
          @user_task_log.delete

          log(:info, "#{'-' * 20} ERROROCCURED #{'-' * 20}")
          debug_log(@user_task_log.errors.full_messages.to_sentence)
          @recorded_log_target = @user_task_log

          render json: {id: [I18n.t('messages.an_error_happened')]}, status: API::ResponseCodes::VALIDATION_FAILED
        end
      else
        render json: @user_task_log.errors, status: API::ResponseCodes::VALIDATION_FAILED
      end
      log(:info, "#{'-' * 20} USERLOGLOGGEREND #{'-' * 20}")
    else
      render json: { id: ["#{I18n.t('messages.task_cant_create_prompt')} #{I18n.t('messages.user_not_working')}"] }, status: API::ResponseCodes::WORKLOG_NONEXISTENT
    end
  end

  def destroy
    @user_task_log = todays_task_logs.where(id: params[:id]).last!
    @user_task_log.delete

    render json: nil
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

  def set_per_page_task_log
    per_page = params[:per_page] || cookies[:per_page]
    params[:per_page] = Pagination::TaskHistory::ALL.include?(per_page.to_i) ? per_page : Pagination::TaskHistory::DEFAULT rescue Pagination::TaskHistory::DEFAULT
    cookies[:per_page] = { value: params[:per_page], expires: 1.day.from_now } if cookies[:per_page] != params[:per_page] && params[:per_page] != Pagination::TaskHistory::DEFAULT
    cookies.delete :per_page if params[:per_page].to_i == Pagination::TaskHistory::DEFAULT
  end

  def set_current_work_log
    @user_work_log = current_work_log
  end
end
