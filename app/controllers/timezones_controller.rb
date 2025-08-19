class TimezonesController < ApplicationController

  def update
    timezone = params[:settings]

    if User.valid_attribute?(:timezone, timezone)
      current_user.update_one_attribute!(:timezone, timezone) if User::SettingChangeable.include?(:timezone)
      render json: current_user, only: :timezone
    else
      render json: ["Validation Failed"], status: API::ResponseCodes::VALIDATION_FAILED
    end
  end

  def user_not_authorized
    contents  = {timezone: I18n.t('messages.not_permitted')}

    if request.xhr?
      render json: contents, status: API::ResponseCodes::UNAUTHORIZED
    else
      respond_to do |format|
        format.js { render json: contents, status: API::ResponseCodes::UNAUTHORIZED }
        format.json { render json: contents, status: API::ResponseCodes::UNAUTHORIZED }
        format.html { redirect_to request.referer, :flash => { :error => I18n.t('messages.not_permitted') } }
      end
    end
  end

  def self.i18n_key
    'labels.time_zone_settings'
  end
end
