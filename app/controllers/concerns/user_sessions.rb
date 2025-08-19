module UserSessions
  extend ActiveSupport::Concern

  included do
    before_filter :set_locale
    before_filter :set_user_timezone
  end

  private

  def set_locale
    requested_locale = current_user ? current_user.locale : (params[:locale] || cookies[:locale])

    I18n.locale = Locale::ALLOWABLE_LOCALES.include?(requested_locale.to_sym) ? requested_locale : I18n.default_locale rescue I18n.default_locale
  end

  def set_user_timezone
    Time.zone = Timezone::SELECTED_TIMEZONE[current_user.timezone] || Timezone::DEFAULT if current_user && current_user.timezone
  end

  def after_sign_out_path_for(resource_or_scope)
    if self.class.parent == RailsAdmin
      rails_admin_path
    else
      root_path
    end
  end

  def check_user_ip
    if  user_signed_in?
      if hashed_sign_in_detail.nil? || (hashed_sign_in_detail.present? && hashed_sign_in_detail != current_user.sign_in_detail_hash)
        remove_login_cookie
        sign_out_and_redirect current_user
      end
    else
      remove_login_cookie
    end
  end

  def remove_login_cookie
    cookies.delete :sign_in_detail
    if user_signed_in? && current_user.nil?
      current_user.update_attribute(:sign_in_detail_hash, nil) unless current_user.sign_in_detail_hash.nil?
    end
  end

  def hashed_sign_in_detail
    Digest::SHA2.hexdigest(cookies[:sign_in_detail] + current_user.encrypted_password) rescue nil
  end
end
