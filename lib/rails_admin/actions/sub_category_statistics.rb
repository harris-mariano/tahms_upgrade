require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdmin
  module Config
    module Actions
      class SubCategoryStatistics < RailsAdmin::Config::Actions::Base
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
          'sub_category_statistics'
        end

        register_instance_option :link_icon do
          'icon-tasks'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_instance_option :controller do
          Proc.new do
            branch_parameter_fix!
            modify_from_to_params!
            find_errors([Admin::RequiredFields::GAME])

            @games = Game.pluck(:name, :id)

            if @errors.empty?
              @fields           = Admin::Fields::SUB_CATEGORY_STATISTICS
              @abstract_object  = SubCategory
              @totals           = {summary_time: 0, count: 0}

              from_time  = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
              to_time    = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
              options    = {add_summary: true, add_average: true, include_count: true}
              conditions = {}

              conditions[:game_id] = params[:game_id].is_a?(Array) ? params[:game_id] : [params[:game_id]].compact unless params[:game_id].blank?
              @selected_games = @games.select{|game| (conditions[:game_id] || []).map(&:to_s).include?(game.last.to_s) }.map{|game| [game.last, game.first]}

              unless params[:branch_id].blank?
                conditions[:users] ||= {}

                conditions[:users][:branch_id] = params[:branch_id]
              end

              unless params[:user_team_id].blank?
                conditions[:users] ||= {}

                conditions[:users][:user_team_id] = params[:user_team_id]
              end

              actions_summary = UserTaskLog.select("sub_categories.#{I18n.locale.to_s}_name as name").joins(:user, :sub_category).where(conditions).work_invalidated(false).summarize(from_time, to_time, :action_id, options)
              @objects = actions_summary.entries.inject([]) do |result, entry|
                result + [entry.symbolize_keys.slice(:summary_time).merge(id: entry["action_id"], count: entry["record_count"], average_time: (entry["summary_average_time"] || 0).to_i, action_name: entry["name"])]
              end

              @objects.each do |item|
                @totals[:summary_time] += item[:summary_time]
                @totals[:count] += (item[:count] || 0)
              end
            end
            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : 200)
              end
              format.csv do
                if @errors.empty?
                  @fields = Admin::Fields::GameStatistics::COMPLETE_GAME_STATISTICS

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
