require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminCurrentWorkStatus
end

module RailsAdmin
  module Config
    module Actions
      class CurrentWorkStatus < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :route_fragment do
          'current_work_status'
        end

        register_instance_option :link_icon do
          'icon-check'
        end

        register_class_option :restrict_branch? do
          true
        end

        # TODO: Make the following code cleaner and readable
        register_instance_option :controller do
          Proc.new do
            branch_parameter_fix!
            set_paper_trail_whodunnit
            params[:purpose] = if params[:purpose].blank?
              Admin::FormPurpose::LIST_ITEMS
            else
              Admin::FormPurpose.constants.map{|c| Admin::FormPurpose.const_get(c)}.include?(params[:purpose]) ? params[:purpose] : Admin::FormPurpose::LIST_ITEMS
            end

            @branches = Branch.all
            @result   = { purpose: params[:purpose], code: API::ResponseCodes::SUCCESS, messages: [], objects: [], target: nil, errors: [] }
            @code     = API::ResponseCodes::SUCCESS
            task_log  = { include: {category: {only: [:id], methods: [:name]}, action: {only: [:id], methods: [:name]}, game: {only: :name}}, only: [:id, :user_id, :task_start, :comment, :count] }
            work_log  = { only: [:id, :user_id, :work_start] }

            case params[:purpose]
            when Admin::FormPurpose::LIST_ITEMS
              conditions = {}
              conditions[:branch_id] = params[:branch_id] unless params[:branch_id].blank? || params[:branch_id].to_s == "0"
              conditions[:user_team_id] = params[:user_team_id]  unless params[:user_team_id].blank? || params[:user_team_id].to_s == "0"

              @result[:objects] = User.currently_working_users(conditions)
              @result[:html]    = render_to_string partial: 'current_work_status_list', locals: { objects: @result[:objects] }, layout: false

            when Admin::FormPurpose::WORK_END_CHECK
              raise Pundit::NotAuthorizedError unless can_edit?(:current_work_status)

              if user_work_log = UserWorkLog.where(id: params[:id]).first
                @result[:target]  = user_work_log.as_json work_log

                if user_work_log.work_end.nil?
                  if current_task = user_work_log.user_task_logs.where(task_end: nil).last
                    @result[:target][:current_task_log] = current_task.as_json task_log

                    @code = API::ResponseCodes::ASSOCIATION_UNENDED
                    @result[:messages] << I18n.t('messages.task_not_yet_ended')
                  end
                else
                  @code = API::ResponseCodes::WORKLOG_ALREADY_END
                  @result[:messages] << I18n.t('messages.action_has_already_completed', action: UserWorkLog.model_name.human)
                end
              else
                @code = API::ResponseCodes::WORKLOG_NONEXISTENT
                @result[:messages] << I18n.t("will_paginate.page_entries_info.single_page.zero", model: UserWorkLog.model_name.human)
              end

            when Admin::FormPurpose::TASK_END_CHECK
              raise Pundit::NotAuthorizedError unless can_edit?(:current_work_status)

              if user_task_log = UserTaskLog.includes(:user_work_log).where(id: params[:id]).first
                @result[:target] = user_task_log.as_json task_log

                if user_task_log.user_work_log.work_end.nil?
                  unless user_task_log.task_end.nil?
                    @code = API::ResponseCodes::TASKLOG_ALREADY_END
                    @result[:messages] << I18n.t('messages.action_has_already_completed', action: UserTaskLog.model_name.human)
                  end
                else
                  @code = API::ResponseCodes::WORKLOG_ALREADY_END
                  @result[:messages] << I18n.t('messages.action_has_already_completed', action: UserWorkLog.model_name.human)
                end
              else
                @code = API::ResponseCodes::WORKLOG_NONEXISTENT
                @result[:messages] << I18n.t("will_paginate.page_entries_info.single_page.zero", model: UserTaskLog.model_name.human)
              end


            when Admin::FormPurpose::TASK_END_EXEC
              raise Pundit::NotAuthorizedError unless can_edit?(:current_work_status)

              if user_task_log = UserTaskLog.joins(:user_work_log).where(task_end: nil, user_work_logs: {work_end: nil}, id: params[:id]).first
                @result[:target] = user_task_log.as_json task_log

                user_task_log.task_end  = params[:task_end]
                user_task_log.action_id = params[:action_id]
                user_task_log.comment   = params[:comment]
                user_task_log.count     = params[:count] unless params[:count].blank?

                if user_task_log.valid?
                  user_task_log.save

                  unless user_task_log.errors.empty?
                    @result[:errors] = user_task_log.errors.full_messages
                    @code = API::ResponseCodes::VALIDATION_FAILED
                  end
                else
                  @result[:errors] = user_task_log.errors.full_messages
                  @code = API::ResponseCodes::VALIDATION_FAILED
                end
              else
                @code = API::ResponseCodes::WORKLOG_NONEXISTENT
                @result[:messages] << I18n.t("will_paginate.page_entries_info.single_page.zero", model: UserTaskLog.model_name.human)
              end
            when Admin::FormPurpose::WORK_END_EXEC
              raise Pundit::NotAuthorizedError unless can_edit?(:current_work_status)

              if user_work_log = UserWorkLog.where(work_end: nil, id: params[:id]).first
                @result[:target] = user_work_log.as_json work_log
                user_task_logs_task_end = user_work_log.user_task_logs.last.task_end

                if current_task = user_work_log.user_task_logs.where(task_end: nil).last
                  @result[:target][:current_task_log] = current_task.as_json task_log

                  @code = API::ResponseCodes::ASSOCIATION_UNENDED
                  @result[:messages] << I18n.t('messages.task_not_yet_ended')
                end

                user_work_log.work_end = params[:work_end]

                if user_work_log.work_end.in_time_zone > user_task_logs_task_end.in_time_zone
                  if user_work_log.valid?
                    user_work_log.save

                    unless user_work_log.errors.empty?
                      @result[:errors] = user_work_log.errors.full_messages
                      @code = API::ResponseCodes::VALIDATION_FAILED
                    end
                  else
                    @result[:errors] = user_work_log.errors.full_messages
                    @code = API::ResponseCodes::VALIDATION_FAILED
                  end
                else
                  @result[:errors] = user_work_log.errors.set(:work_end, [I18n.t('messages.work_end_greater_task_end', {task_end: user_task_logs_task_end.in_time_zone.strftime('%Y-%m-%d %H:%M:%S')})])
                  @code = API::ResponseCodes::VALIDATION_FAILED
                end
              else
                @code = API::ResponseCodes::WORKLOG_NONEXISTENT
                @result[:messages] << I18n.t("will_paginate.page_entries_info.single_page.zero", model: UserWorkLog.model_name.human)
              end
            else
            end


            respond_to do |format|
              format.html do
                render @action.template_name, status: @code
              end
              format.js do
                render json: @result, status: @code
              end
            end
          end
        end
      end
    end
  end
end
