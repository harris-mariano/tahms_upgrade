class Session::SessionsController < Devise::SessionsController
  before_filter :configure_sign_in_params, only: [:create]
  skip_before_filter :check_user_ip

  # GET /resource/sign_in
  def new
    super
  end

  # POST /resource/sign_in
  def create
    remove_login_cookie
    self.resource = warden.authenticate!(auth_options)
    set_flash_message(:notice, :signed_in) if is_flashing_format?
    sign_in(resource_name, resource)
    yield resource if block_given?
    add_cookie
    respond_with resource, location: after_sign_in_path_for(resource)
  end

  # DELETE /resource/sign_out
  def destroy
    super
    remove_login_cookie
  end

  protected
  def add_cookie
    cookies[:sign_in_detail] = "#{Time.now.utc.to_i}_#{current_user.current_sign_in_ip}" #use system time
    current_user.update_attribute(:sign_in_detail_hash, hashed_sign_in_detail)
  end

  # You can put the params you want to permit in the empty array.
  def configure_sign_in_params
    devise_parameter_sanitizer.for(:sign_in) << :attribute
  end
end
