class PublicActionsController < ApplicationController
  skip_before_filter :authenticate_user!

  def index
  end

  def server_time
    @server_time = Time.zone.now
    respond_to do |format|
      format.html { redirect_to main_path }
      format.json { render :json => @server_time.to_s.to_json }
    end
  end

  def change_locale
    if params[:settings] && params[:settings][:locale]
      cookies[:locale] = { value: params[:settings][:locale], expires: 1.day.from_now } if Locale::ALLOWABLE_LOCALES.include?(params[:settings][:locale].to_sym)
    end

    redirect_to request.referer
  end
end