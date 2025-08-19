class LocalesController < ApplicationController
  skip_before_filter :authenticate_user!, only: [:change_locale]
  skip_before_filter :check_authorization, only: [:change_locale]

  def update
    locale = ( params[:settings][:locale] rescue nil == nil ? params[:settings] : params[:settings][:locale] )

    if User.valid_attribute?(:locale, locale)
      current_user.update_one_attribute!(:locale, locale) if User::SettingChangeable.include?(:locale)

      if request.xhr?
        render json: current_user, only: :locale
      else
        redirect_to request.referer
      end
    else
      if request.xhr?
        render json: ["Validation Failed"], status: API::ResponseCodes::VALIDATION_FAILED
      else
        redirect_to request.referer
      end
    end
  end

  def user_not_authorized
    contents  = {locale: I18n.t('messages.not_permitted')}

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
    "labels.locale"
  end

end
