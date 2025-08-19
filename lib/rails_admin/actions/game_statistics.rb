require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdmin
  module Config
    module Actions
      class GameStatistics < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'game_statistics'
        end

        register_instance_option :link_icon do
          'fa fa-gamepad'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            modify_from_to_params!
            branch_parameter_fix!
            find_errors([Admin::RequiredFields::ACTION])

            @fields = Admin::Fields::GameStatistics::GAME_STATISTICS
            @abstract_object = Game

            @actions    = SubCategory.joins(:main_category).where(main_categories: {en_name: DefaultProperties::MainCategories::WORK})
            @companies  = Company.all
            @teams      = UserTeam.all
            @users      = User.all
            @users_list = @users.each_with_object({}) do |user, users|
              if users.has_key?(key = user.user_team_id || 0)
                users[key] << [user.name, user.id]
              else
                users[key] = [[user.name, user.id]]
              end
            end

            @target = UserTeam.find_by_id(params[:team_id])

            @objects_hashes = {}
            
            if @errors.empty?
              params[:action_id] = params[:action_id].blank? ? @actions.map(&:id) : (params[:action_id].is_a?(Array) ? params[:action_id] : [params[:action_id]].compact)
              params[:user_id] = params[:user_id].blank? ? User.all.map(&:id) : (params[:user_id].is_a?(Array) ? params[:user_id] : [params[:user_id]].compact)
              company_query = params[:company_id]

              company     = @companies.detect{|company| company.id.to_s == params[:company_id].to_s}
              conditions  = {}
              conditions[:action_id] = @actions.select{|action| params[:action_id].map(&:to_s).include?(action.id.to_s)}

              if @target.is_a? UserTeam
                conditions[:users] = {user_team_id: @target.id}
              end

              unless params[:company_id].blank?
                conditions[:games] ||= {}

                conditions[:games][:company_id] = params[:company_id]
              end

              unless params[:branch_id].blank?
                conditions[:users] ||= {}

                conditions[:users][:branch_id] = params[:branch_id]
              end

              unless params[:user_id].blank?
                conditions[:users] ||= {}

                conditions[:users][:id] = params[:user_id]
              end

              from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
              to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day

              games_summary_by_user = UserTaskLog.select("games.name, company_id").joins(:user, :game).where(conditions.except(:company_id)).work_invalidated(false).summarize(from_time, to_time, [:game_id, :user_id], add_summary: true, add_average: true, include_count: true, include_log_count: true)
              company_summary_by_user = UserTaskLog.joins(:user, :game).where(conditions.except(:company_id)).work_invalidated(false).summarize(from_time, to_time, [:company, :user_id], add_average: true, include_log_count: true)

              game_hashes = games_summary_by_user.group_by{ |g| g["game_id"] }.map do |game_id, entries|
                game_name  = entries[0]["name"]
                company_id = entries[0]["company_id"]
                summary_time = entries.inject(0){ |sum, e| sum + e["summary_time"] }
                count = entries.inject(0){ |sum, e| sum + e["log_count"] }
                { id: game_id, name: game_name, company_id: company_id, summary_time: summary_time, count: count, average_time: (summary_time / count) }
              end

              game_items    = game_hashes.group_by{|game| game[:company_id]}
              company_items = company_summary_by_user.group_by{ |c| c["company_id"] }.map do |company_id, entries|
                company = @companies.detect{|company| company.id == company_id}
                next if company.blank?

                count = entries.inject(0){ |sum, e| sum + e["log_count"] }
                average_time = entries.inject(0){ |sum, e| sum + e["summary_average_time"].to_i * e["log_count"] } / count
            
                [ company_id, { id: company_id, name: company.name, count: count, average_time: average_time, games: game_items[company.id] }]
              end.compact

              if conditions[:company_id].present?
                company_items = company_items.select{|entry| entry[1][:id] == conditions[:company_id]}
              end
              
              @objects_hashes['summary'] = company_items.to_h
              
              custom_conditions = {}
              custom_conditions[:id] = params[:user_id]
              custom_conditions[:branch_id] = params[:branch_id] unless Branch.find_by(id: params[:branch_id]).blank?
              custom_conditions[:user_team_id] = params[:team_id] unless UserTeam.find_by(id: params[:team_id]).blank?
              @target = User.where(custom_conditions)
                      
              unless @target.blank?        
                @target.each do |target_user|
                  params[:action_id] = params[:action_id].blank? ? @actions.map(&:id) : (params[:action_id].is_a?(Array) ? params[:action_id] : [params[:action_id]].compact)
                  company_query = params[:company_id]

                  company     = @companies.detect{|company| company.id.to_s == params[:company_id].to_s}
                  conditions  = {}
                  conditions[:action_id] = @actions.select{|action| params[:action_id].map(&:to_s).include?(action.id.to_s)}

                  if target_user.is_a? User
                    conditions[:user_id] = target_user.id
                  elsif target_user.is_a? UserTeam
                    conditions[:users] = {user_team_id: target_user.id}
                  end
                  
                  unless params[:company_id].blank?
                    conditions[:games] ||= {}
                    conditions[:games][:company_id] = params[:company_id]
                  end

                  unless params[:branch_id].blank?
                    conditions[:users] ||= {}
                    conditions[:users][:branch_id] = params[:branch_id]
                  end

                  from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
                  to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day

                  games_summary   = games_summary_by_user.select{ |log| log["user_id"] == target_user.id }
                  company_summary = company_summary_by_user.select{ |log| log["user_id"] == target_user.id }

                  game_hashes = games_summary.entries.inject([]) do |result, entry|
                    result + [entry.symbolize_keys.slice(:name, :summary_time).merge(id: entry["game_id"], count: entry["log_count"], average_time: (entry["summary_average_time"] || 0).to_i, company_id: entry["company_id"])]
                  end

                  game_items    = game_hashes.group_by{|game| game[:company_id]}
                  company_items = company_summary.entries.map do |item|
                    company = @companies.detect{|company| company.id == item["company_id"]}
                    next if company.blank?
                    [company.id, {id: company.id, name: company.name, count: item["log_count"], average_time: (item["summary_average_time"] || 0).to_i, games: game_items[company.id]}]
                  end.compact

                  if conditions[:company_id].present?
                    company_items = company_items.select{|entry| entry[1][:id] == conditions[:company_id]}
                  end
                    
                  @objects_hashes[target_user.id] = company_items.to_h
                end
              end
            end
            @objects_hashes.delete_if { |key, value| value.blank? }

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : 200)
              end
              format.csv do
                if @errors.empty?
                  stream = render_to_string(partial: @action.template_name.to_s)
                  stream.encode!(Encoding::Shift_JIS, {invalid: :replace, undef: :replace, :replace => "?"}) if current_user.locale == "ja"
                  send_data(stream, :type=>"text/csv",:filename => "#{@action.template_name}-#{Time.current.to_i}.csv")
                else
                  flash[:error] = @errors.join("\n")
                  redirect_to :back
                end
              end
            end
          end
        end
      end
    end
  end
end

