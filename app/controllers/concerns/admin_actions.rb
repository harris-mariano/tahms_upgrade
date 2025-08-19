module AdminActions
  extend ActiveSupport::Concern
  include ActionView::Helpers::DateHelper

  included do
    before_filter :lock_resource!, only: [:edit], if: [:admin_controller?, :is_lockable?]
    after_filter :unlock_resource!, only: [:edit], if: [:admin_controller?, :is_lockable?, :is_update?]
    after_filter :mark_read, only: [:show, :edit], if: [:admin_controller?, :is_notifiable?, :is_get?]

    rescue_from Exceptions::LockedResourceException, with: :resource_is_locked
  end

  def is_get?
    request.get?
  end

  def is_update?
    request.post? || request.put?
  end

  def is_lockable?
    model_klass.lockable? rescue false
  end

  def is_notifiable?
    model_klass == SystemNotification rescue false
  end

  def model_klass
    params[:model_name].classify.constantize
  end

  def model_item
    model_klass.find(params[:id])
  end

  def admin_controller?
    self.class.parent == RailsAdmin
  end

  def lock_resource!
    target = model_item

    if target.unlocked? || (!target.unlocked? && target.locked_by == current_user)
      target.update_one_attribute!(:locked_at, Time.current)
      target.update_one_attribute!(:locked_by, current_user)
    else
      raise Exceptions::LockedResourceException
    end
  end

  def unlock_resource!
    target = model_item

    if target.unlocked? || (!target.unlocked? && target.locked_by == current_user)
      target.update_one_attribute!(:locked_at, nil)
      target.update_one_attribute!(:locked_by, nil)
    else
      raise Exceptions::LockedResourceException
    end
  end

  def mark_read
    model_item.update_attribute(:read, true)
  rescue
    # Nothing to do here
  end

  def resource_is_locked
    respond_to do |format|
      time = time_ago_in_words(model_item.lock_time_remaining.seconds.from_now, include_seconds: true)
      user = model_item.locked_by.name rescue I18n.t('labels.someone')
      message = I18n.t('messages.someone_updates_record', someone: user, record: model_klass.model_name.human, time: time)

      format.js { render json: { error: message }, status: :bad_request }
      format.json { render json: { error: message }, status: :bad_request }
      format.html do
        flash[:alert] = message
        redirect_to index_path(model_name: params[:model_name])
      end
    end
  end

  def paginate_hisory(items)
    items.page(params[:page]).per(params[:all] ? items.count : RailsAdmin::Config.default_items_per_page || 20)
  end

  def history_action
    if request.get? # SHOW
      @version = PaperTrail::Version.find(params[:version_id]) if params[:version_id] rescue false

      if @version
        render partial: 'version', layout: false
      else
        @users = User.all
        @games = Game.all
        @sub_categories = SubCategory.all
        @main_categories = MainCategory.all

        @filters = []
        @filters = if @abstract_model.model_name == "UserTaskLog"
          ["category_id", "action_id", "game_id", "user_id", "count", "comment"]
        elsif @abstract_model.model_name == "UserWorkLog"
          ["user_id"]
        end

        changes_condition = params.permit(@filters).select{|param_key, param_value| param_value.present? }
        objects_condition = { item_type: params[:model_name].camelize, item_id: params[:id] }.compact

        unless can_access_all_branches? #TODO improve branch searching
          joins_statement = "LEFT JOIN #{@abstract_model.model.table_name} ON #{@abstract_model.model.table_name}.id = item_id"
          objects_condition["#{@abstract_model.model.table_name}.user_id"] = current_user.try(:branch).try(:user_ids)
        end

        objects_condition[:whodunnit] = params[:updated_by_id] unless params[:updated_by_id].blank?

        change = PaperTrail::Version.where_object_changes_regex(changes_condition).where_values.reduce(:and)
        itself = PaperTrail::Version.where_object(changes_condition).where_values.reduce(:and)

        items = PaperTrail::Version.includes(item: :user).joins(joins_statement).where(objects_condition)
        items = if !change.nil? && !itself.nil?
          items.where(change.or(itself))
        elsif itself.nil?
          items.where(change)
        elsif change.nil?
          items.where(itself)
        end

        @history = paginate_hisory(items)

        if (params[:page].to_i > @history.total_pages rescue true)
          params[:page] = 1

          @history = paginate_hisory(items)
        end

        @deleted_objects = @abstract_model.model.deleted.where(id: @history.map(&:item_id)) rescue []

        render @action.template_name
      end

    elsif request.put? # ROLLBACK
      begin
        if @version.event == "create"
          @record = @version.item_type.constantize.find(@version.item_id)
          @result = @record.destroy
        else
          @record = @version.reify
          @result = @record.save
        end

        if @result
          if @version.event == "create"
            flash[:success] = t 'admin.history_rollback.rollback_destroy'
          else
            flash[:success] = t 'admin.history_rollback.rollback_success'
          end
        else
          flash[:error] = t 'admin.history_rollback.rollback_impossible'
        end
      rescue ActiveRecord::RecordNotFound
        flash[:error] = t 'admin.history_rollback.version_not_found'
        redirect_to :action => :history_index
      rescue ActiveRecord::InvalidForeignKey
        flash[:error] = t 'admin.history_rollback.rollback_violates_foreign_key'
      end

      redirect_to :action => :history_index
    end
  end
end
