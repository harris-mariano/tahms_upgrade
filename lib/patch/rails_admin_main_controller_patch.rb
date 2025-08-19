require 'rails_admin/main_controller'

module RailsAdmin
  class MainController < RailsAdmin::ApplicationController
    alias_method :old_get_sort_hash, :get_sort_hash

    def get_object
      fail(RailsAdmin::ObjectNotFound) unless (@object = fetch_current_object)
    end

    def fetch_current_object
      RailsAdmin::Adapters::ActiveRecord::AbstractObject.new policy_scope(@abstract_model.model).where(id: params[:id]).first
    rescue Pundit::NotDefinedError
      @abstract_model.get(params[:id])
    end

    def check_for_cancel
      return if params[:bulk_ids] == nil && params[:bulk_action] == "export" # if 'Export' is clicked without any selected records

      return unless params[:_continue] || (params[:bulk_action] && !params[:bulk_ids])
      redirect_to(back_or_index, notice: t('admin.flash.noaction'))
    end

    def bulk_action
      redirect_to "/admin/#{params[:model_name]}/export" and return if params[:bulk_ids] == nil && params[:bulk_action] == "export"

      send(params[:bulk_action]) if params[:bulk_action].in?(RailsAdmin::Config::Actions.all(controller: self, abstract_model: @abstract_model).select(&:bulkable?).collect(&:route_fragment))
    end

    def list_entries(model_config = @model_config, auth_scope_key = :index, additional_scope = get_association_scope_from_params, pagination = !(params[:associated_collection] || params[:all] || params[:bulk_ids]))
      scope = get_current_scope(model_config, auth_scope_key)

      if not scope.count.zero?
        if auth_scope = @authorization_adapter && @authorization_adapter.query(auth_scope_key, model_config.abstract_model)
          scope = scope.merge(auth_scope)
        end

        scope = scope.instance_eval(&additional_scope) if additional_scope

        if model_config.abstract_model.model.include?(TimeScopable)
          scope = scope.start_to_end_scope(params[:from], params[:to]) unless params[:from].blank? && params[:to].blank?
          scope = scope.with_timescoped_fields(include_all: true, add_duration: {alias_name: "time_difference"}, time_difference_average: {alias_name: "time_difference_average"}) unless params[:sort].blank?
        end
      else
        flash.now[:notice] = I18n.t('messages.select_filter')
      end

      get_collection(model_config, scope, pagination)
    end

    def handle_save_error(whereto = :new)
      flash.now[:error] = I18n.t('admin.flash.error', name: @model_config.label, action: I18n.t("admin.actions.#{@action.key}.done").html_safe).html_safe
      flash.now[:error] += %(<br>- #{@object.errors.full_messages.join('<br>- ')}).html_safe
      @modal_request = request.xhr?

      respond_to do |format|
        format.html { render whereto, status: :not_acceptable }
        format.js   { render whereto, layout: false, status: :not_acceptable }
      end
    end

    def get_sort_hash(model_config)
      result = old_get_sort_hash(model_config)
      result[:sort] = "time_difference" if result[:sort] == "#{abstract_model.table_name}.time_difference"
      result[:sort] = "time_difference_average" if result[:sort] == "#{abstract_model.table_name}.time_difference_average"

      result
    end

    def get_current_scope(model_config, auth_scope_key)
      model = eval(model_config.abstract_model.model_name)
      return model.none if filter_empty_log_model?(model) && auth_scope_key == :index

      model_config.abstract_model.scoped
    end

    def filter_empty_log_model?(model)
      (model == UserTaskLog || model == UserWorkLog) && params[:f].blank?
    end
  end
end
