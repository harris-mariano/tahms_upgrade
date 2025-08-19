class ApplicationController < ActionController::Base
  include Pundit
  include Permissible
  include ParameterHelper
  include UserLogging
  include UserSessions
  include LogSummarizable
  include AdminActions

  layout "application"
  helper :all

  before_filter :check_user_ip, :set_user_timezone
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :set_paper_trail_whodunnit
  before_filter :set_current_user

  protect_from_forgery

  # TODO: provide a better way
  def self.update_on_post
    false
  end

  def set_current_user
    User.current = current_user
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.for(:sign_up) do |u|
      u.permit(:name, :login_id, :password, :password_confirmation)
    end
    devise_parameter_sanitizer.for(:account_update ) do |u|
      u.permit(:name, :login_id, :password, :password_confirmation, :current_password)
    end
  end

  private

  def find_errors(required_fields = [], options = {})
    @errors = []

    start_time  = params[:from] ? Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day.to_i : nil
    end_time    = params[:to] ? Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day.to_i : nil

    if params[:submitted].blank? || (params[:submitted].present? && params[:submitted].to_s != "1")
      @errors << I18n.t("messages.please_press_select")
    else
      @errors << I18n.t('errors.format', attribute: I18n.t("labels.from"), message: I18n.t('errors.messages.blank')) if start_time.nil?
      @errors << I18n.t('errors.format', attribute: I18n.t("labels.to"), message: I18n.t('errors.messages.blank')) if end_time.nil?

      if(start_time.present? && end_time.present?)
        @errors << I18n.t("messages.invalid_to_date") if start_time > end_time
        # @errors << I18n.t("messages.date_from_to_exceeded_year") if (end_time - start_time) > TimeLimits::YEAR
      end
    end
  end
end
