class ProfilesController < ApplicationController
  def settings
    @permissions = []

    {
      Permission::MODEL_CATEGORY => Permission::MODEL_OBJECTS,
      Permission::ADMIN_CATEGORY => Permission::ADMIN_OBJECTS,
      Permission::FRONT_CATEGORY => Permission::FRONT_OBJECTS
    }.each do |category, items|
      items.each do |item|
        permission = permission_for(item)

        @permissions << permission unless permission.permit == Permission::HIDE_PERMIT
      end
    end
  end

  def wiki
  end

  # TODO: provide a better way
  def self.update_on_post
    true
  end

  private
  def user_not_authorized
    key_value = params[:settings] || {}
    contents = action_name == "settings" ? key_value.inject({}){|r, (p, v)| r.merge({p => I18n.t('messages.not_permitted')})} : {locale: I18n.t('messages.not_permitted')}

    if request.xhr?
      render json: contents, status: API::ResponseCodes::UNAUTHORIZED
    else
      respond_to do |format|
        format.js { render json: contents, status: API::ResponseCodes::UNAUTHORIZED }
        format.json { render json: contents, status: API::ResponseCodes::UNAUTHORIZED }
        format.html { render partial: 'shared/user_not_authorized', layout: 'layouts/blank' }
      end
    end
  end
end
