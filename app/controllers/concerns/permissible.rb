module Permissible
  extend ActiveSupport::Concern

  included do
    # around_filter :add_request_method
    before_filter :authenticate_user!, :load_user_groups
    before_filter :authorize_action!, unless: :devise_controller?

    helper_method :has_admin_access?, :get_safest_permitted_path
    helper_method :can_access_all_branches?
    helper_method :current_user_group
    helper_method :permission_for
    helper_method :can_view?, :can_edit?

    rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
    rescue_from Exceptions::UserPermanentException, with: :permanent_user_cannot_be_deleted

    rescue_from RailsAdmin::ModelNotFound, with: :user_not_authorized
  end

  # NOTE: until there is no better way of accessing request method from admin, please maintain this one
  # TODO: Please check that this works in production with load balancer
  def add_request_method
    Thread.current[:request_method] = request.method
    Thread.current[:request_action] = action_name

    begin
      yield
    ensure
      Thread.current[:request_method] = nil
      Thread.current[:request_action] = nil
    end
  end

  def dashboard
    if current_user.is_permanent?
      redirect_to user_today_status_path
    else
      context = (current_user.user_group || current_user.build_user_group).permissions.where.not(permit: Permission::HIDE_PERMIT)

      redirect_url = if permission = context.where(key: Permission::ADMINS).first
        send("#{permission.key}_path")
      elsif permission = context.where(key: Permission::ADMINS).first
        send("#{permission.key}_path")
      elsif permission = context.where(key: Permission::MODELS).first
        index_path(model_name: permission.key.underscore)
      elsif params[:action] == "delete" && params[:model_name] == "user" && object.is_permanent? && can_edit?(User)
        flash[:error] = I18n.t("cannot_delete_admin")
        index_path(model_name: params[:model_name])
      end

      if redirect_url
        redirect_to redirect_url
      else
        render partial: 'shared/user_not_authorized', layout: 'layouts/blank', status: 403
      end
    end
  end

  def permission_category
    self.class.permission_category
  end

  def permission_key
    self.class.permission_key
  end

  def restrict_branch?
    self.class.restrict_branch?
  end

  def authorize_action!(action = action_name)
    if !is_admin_page?
      if selected_policy = policy(self)
        if self.class.update_on_post && request.post?
          unless selected_policy.update?
            raise Pundit::NotAuthorizedError, query: action, record: controller_name, policy: selected_policy
          end
        else
          authorize self, "#{action}?".to_sym
        end
      else
        logger.info "\e[31m #{'-' * 20} ATTENTION: #{controller_name} controller has no Pundit Policy  #{'-' * 20} \e[0m"
        raise Pundit::NotAuthorizedError
      end
    end
  end

  def load_user_groups
    ActiveRecord::Associations::Preloader.new.preload(current_user_group, :permissions) unless current_user_group.permissions.loaded?
  end

  # TODO: use policy helper
  def formulated_policy(item, user_group = nil)
    policy = if item.permission_category == Permission::FRONT_CATEGORY
      (item.is_a?(Class) ? item : item.class).policy_class
    else
      ApplicationPolicy
    end

    user = if user_group.nil?
      current_user
    else
      User.new(user_group: user_group)
    end

    policy.new(user, item)
  end

  def can_view?(item, user_group = nil)
    item = RailsAdmin::Config::Actions.find item.to_sym rescue Permission if item.is_a?(Symbol)

    selected_policy = formulated_policy(item, user_group)

    case item.permission_category
    when Permission::FRONT_CATEGORY
      selected_policy.show?
    when Permission::MODEL_CATEGORY
      selected_policy.rails_admin?(:show)
    when Permission::ADMIN_CATEGORY
      selected_policy.rails_admin?(item.permission_key)
    end
  end

  def can_edit?(item, user_group = nil)
    item = RailsAdmin::Config::Actions.find item.to_sym rescue Permission if item.is_a?(Symbol)

    selected_policy = formulated_policy(item, user_group)

    case item.permission_category
    when Permission::FRONT_CATEGORY
      selected_policy.edit?
    when Permission::MODEL_CATEGORY
      selected_policy.rails_admin?(:edit)
    when Permission::ADMIN_CATEGORY
      selected_policy.request_method = "post"
      selected_policy.rails_admin?(item.permission_key)
    end
  end

  def has_admin_access?
    return true if current_user.is_permanent?

    load_user_groups
    !current_user_group.permissions.select{|permission| permission.category.in?([Permission::MODEL_CATEGORY, Permission::ADMIN_CATEGORY]) && permission.permit.to_s != Permission::HIDE_PERMIT.to_s }.count.zero?
  end

  def permission_for(item, user: nil, user_group: nil)
    item = RailsAdmin::Config::Actions.find(item) if item.is_a?(Symbol)

    if (user && user.is_permanent?) || (user.nil? && user_group.nil? && current_user.is_permanent?)
      Permission.new(
      category: item.permission_category,
      key: item.permission_key,
      permit: Permission::EDIT_PERMIT,
      access_all_branch: true,
      user_group_id: user_group.nil? ? (user || current_user).user_group_id : user_group.id
      )
    else
      group = user_group.nil? ? (user || current_user).try(:user_group) : user_group
      blank = Permission.new(
      key: item.permission_key,
      permit: Permission::HIDE_PERMIT,
      category: item.permission_category,
      user_group_id: group.id,
      access_all_branch: false
      )

      ActiveRecord::Associations::Preloader.new.preload(group, :permissions) unless group.permissions.loaded?

      item_found = group.permissions.find{|permission| permission.category == item.permission_category && permission.key.to_s == item.permission_key.to_s }

      item_found || blank
    end
  end

  def current_user_group
    current_user.user_group || current_user.build_user_group rescue UserGroup.new
  end

  def current_object
    if rails_admin
      if action_name.to_sym.in?(Permission::EXCLUDED_ACTIONS)
        params[:model_name].classify.constantize rescue ApplicationRecord
      else
        RailsAdmin::Config::Actions.find action_name.to_sym
      end
    else
      controller
    end
  end

  def can_access_all_branches?
    formulated_policy(current_object).can_acces_all_branch?
  end

  # TODO: have option if for front or for admin
  def get_safest_permitted_path(include_front = false)
    return unless has_admin_access?

    if current_user.is_permanent?
      rails_admin.user_today_status_path
    else
      context = (current_user.user_group || current_user.build_user_group).permissions.where.not(permit: Permission::HIDE_PERMIT)

      if permission = context.where(key: Permission::ADMINS).first
        rails_admin.send("#{permission.key}_path")
      elsif permission = context.where(key: Permission::MODELS).first
        rails_admin.index_path(model_name: permission.key.underscore)
      elsif is_admin_page? && params[:action] == "delete" && params[:model_name] == "user" && object.is_permanent? && can_edit?(User)
        flash[:error] = I18n.t("cannot_delete_admin")
        rails_admin.index_path(model_name: params[:model_name])
      else
        (is_admin_page? ? main_app : self).settings_profiles_path if include_front
      end
    end
  end

  private

  def is_admin_page?
    self.class.parent == RailsAdmin
  end

  def is_admin_url?(request_url)
    uri = URI::parse(request_url)

    uri.path.starts_with?('/admin') || uri.path.starts_with?('admin')
  end

  def can_view_url?(url)
    uri = URI::parse(url)

    recognized = Rails.application.routes.recognize_path(uri.path)
    recognized = rails_admin.routes.recognize_path(uri.path.sub(/^\/?admin/, '')) if recognized[:not_found].present?
    controller = "#{recognized[:controller]}_controller".camelize.constantize

    if controller == RailsAdmin::MainController
      if recognized[:action].to_sym.in?(Permission::ADMINS)
        can_view?(recognized[:action].to_sym)
      elsif recognized[:model_name].classify.in?(Permission::MODELS)
        can_view?(recognized[:model_name].classify.constantize)
      end
    else
      can_view?(controller)
    end
  rescue ActionController::RoutingError
    false
  end

  def user_not_authorized
    respond_to do |format|
      format.js { render json: { error: I18n.t('messages.not_permitted') }, status: :unauthorized }
      format.json { render json: { error: I18n.t('messages.not_permitted') }, status: :unauthorized }
      format.html do
        if is_admin_page?
          redirect_url = if request.referrer.present? && is_admin_url?(request.referrer) && can_view_url?(request.referrer)
            request.referrer
          else
            get_safest_permitted_path
          end

          if redirect_url
            redirect_to redirect_url, :flash => { :error => I18n.t('messages.not_permitted') }
          else
            render partial: 'shared/user_not_authorized', layout: 'layouts/blank', status: 401
          end
        else
          redirect_to settings_profiles_path, :flash => { :error => I18n.t('messages.not_permitted') }
        end
      end
    end
  end

  def permanent_user_cannot_be_deleted
    redirect_to request.referer, :flash => { :error => I18n.t("cannot_delete_admin") }
  end

  module ClassMethods
    def policy_class
      self.name.underscore.sub("_controller", "_policy").classify.constantize rescue nil
    end

    def permission_key
      self.name
    end

    def permission_category
      parent == RailsAdmin ? Permission::ADMIN_CATEGORY : Permission::FRONT_CATEGORY
    end

    def restrict_branch?
      false
    end
  end
end
