require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminUserTodayStatus
end

module RailsAdmin
  module Config
    module Actions
      class UserTodayStatus < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :pjax? do
          false
        end

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          ''
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            modify_from_to_params!
            branch_parameter_fix!
            find_errors([Admin::RequiredFields::SCOPE])

            params[:show_no_data] = RadioScope::NO if params[:show_no_data].blank?

            @teams = UserTeam.all
            @users = User.all

            if @errors.empty?
              conditions  = {}
              grouping    = nil
              items       = []
              key         = nil
              categories  = MainCategory.all

              @common_category_key_names = categories.collect{|x| x.name.downcase }

              from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
              to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
              date_cond  = UserWorkLog.between_condition(from_time, to_time)
              options    = {add_summary: true, add_average: true, include_count: true}
              key_params = :user_team_id

              if params[:scope] == Admin::Fields::TodayStatus::USER_SCOPE
                items = if params[:user_id].blank?
                  @users
                else
                  ids = (params[:user_id].is_a?(Array) ? params[:user_id] : [params[:user_id]].compact).map(&:to_s)

                  @users.select{|user| (ids.blank? || (!ids.blank? && ids.include?(user.id.to_s))) }
                end

                grouping = :user_id
                key = :user_id
                conditions[:user_id] = items
              else
                items = if params[:user_team_id].blank?
                  @teams
                else
                  ids = (params[:user_team_id].is_a?(Array) ? params[:user_team_id] : [params[:user_team_id]].compact).map(&:to_s)

                  @teams.select{|team| (ids.blank? || (!ids.blank? && ids.include?(team.id.to_s))) }
                end

                conditions[:users] = {user_team_id: items}
                grouping = {user: :user_team_id}
                key = :user_team_id
              end

              unless params[:branch_id].blank?
                conditions[:users] ||= {}
                conditions[:users][:branch_id] = params[:branch_id]
              end

              total_login_time_by_user = UserWorkLog.joins(:user).where(conditions).summarize(from_time, to_time, [:user_id, {user: :user_team_id}], options)
              all_login_count  = total_login_time.entries.first["record_count"].to_i rescue 1
              category_summary_by_user = UserTaskLog.joins(:user, :user_work_log).where(date_cond).where(conditions).work_invalidated(false).summarize(from_time, to_time, [:category_id, :user_id, {user: :user_team_id}], options)

              work_log_info = total_login_time_by_user.group_by{ |e| e[key.to_s] }.map do |scope_id, entries| 
                record_count = entries.inject(0){ |sum, e| sum += e["record_count"] }
                summary_time = entries.inject(0){ |sum, e| sum += e["summary_time"] }

                { key.to_s => scope_id, "record_count" => record_count, "summary_time" => summary_time, "summary_average_time" => (summary_time.to_f/record_count).round(4) }
              end.map{ |item| [item[key.to_s], item] }.to_h

              task_log_info = category_summary_by_user.group_by{ |e| e[key.to_s] }.map do |scope_id, entries|
                logs = entries.group_by{ |e| e["category_id"] }.map do |category_id, category_entries| 
                  record_count = category_entries.inject(0){ |sum, e| sum += e["record_count"] }
                  summary_time = category_entries.inject(0){ |sum, e| sum += e["summary_time"] }

                  { "category_id" => category_id, key.to_s => scope_id, "record_count" => record_count, "summary_time" => summary_time, "summary_average_time" => (summary_time.to_f/record_count).round(4) }
                end

                [scope_id, logs]
              end.to_h

              @objects = items.inject({}) do |result, item|
                work_target = work_log_info[item.id].blank? ? (params[:show_no_data].to_s == RadioScope::YES.to_s ? {"summary_time" => 0, "no_data" => true} : nil) : work_log_info[item.id]

                if work_target
                  item_data = User.user_today_status_calculations(item, work_target, task_log_info, categories)

                  result.merge(item.id => item_data)
                else
                  result
                end
              end
              
              unless params[:scope] == Admin::Fields::TodayStatus::USER_SCOPE
                @objects.each do |key, value|
                  items = @users.select{ |u| u.user_team_id == key }
                  
                  grouping = :user_id
                  key = :user_id
                  conditions[:user_id] = items
                  
                  unless params[:branch_id].blank?
                    conditions[:users] ||= {}
                    conditions[:users][:branch_id] = params[:branch_id]
                  end

                  total_login_time = total_login_time_by_user.select{ |e| items.map(&:id).include? e["user_id"] }
                  all_login_count  = total_login_time.entries.first["record_count"].to_i rescue 1
                  category_summary = category_summary_by_user.select{ |e| items.map(&:id).include? e["user_id"] }

                  work_log_info = Hash[total_login_time.entries.map{|item| [item[key.to_s], item]}]
                  task_log_info = category_summary.entries.group_by {|category| category[key.to_s] }

                  value[:users] = items.inject({}) do |result, item|
                    item_data   = {name: item.name, id: item.id}
                    work_target = work_log_info[item.id].blank? ? (params[:show_no_data].to_s == RadioScope::YES.to_s ? {"summary_time" => 0, "no_data" => true} : nil) : work_log_info[item.id]
                    
                    if work_target
                      item_data = User.user_today_status_calculations(item, work_target, task_log_info, categories)

                      result.merge(item.id => item_data)
                    else
                      result
                    end
                  end
                end
                @team_scope = true
              end
            end #end of if errors are empty
          end
        end

        register_instance_option :link_icon do
          'icon-eye-open'
        end
      end
    end
  end
end
