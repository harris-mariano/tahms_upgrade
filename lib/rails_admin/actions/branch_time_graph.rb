require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

require_dependency 'math_utilities'

module RailsAdminBranchTimeGraph
end

include MathUtil
module RailsAdmin
  module Config
    module Actions
      class BranchTimeGraph < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'branch_time_graph'
        end

        register_instance_option :link_icon do
          'icon-globe'
        end

        register_instance_option :controller do
          Proc.new do
            params[:from] = nil if params[:from].blank?
            params[:to] = nil if params[:to].blank?
            unless params[:clear]
              params[:from] ||= Date.current.strftime(t('admin.misc.filter_date_format_strftime'))
              params[:to] ||= Date.current.strftime(t('admin.misc.filter_date_format_strftime'))
            end
            from_date =  Date.strptime(params[:from], t('admin.misc.filter_date_format_strftime')) rescue Date.current
            to_date =  Date.strptime(params[:to], t('admin.misc.filter_date_format_strftime')) rescue Date.current

            task_logs = UserTaskLog.joins(user: :branch).where(task_end: (from_date.beginning_of_day)..(to_date.end_of_day)).includes(user: :user_team)
            task_time_collection = Hash.new { |hash, key| hash[key] = [] }
            @data_hash            = Hash.new { |hash, key| hash[key] = {} }
            @largest_sum_time = 0
            @largest_average_time = 0

            task_logs.each do |task|
              if params[:grouping] == "team"
                grouping = task.user.user_team.try(:name) || "N/A"
              else
                grouping = task.user.branch.try(:name) || "N/A"
              end
              task_time_collection[grouping] << task.duration
            end

            task_time_collection.each do |k, v|
              task_log_times = v.sort
              count = task_log_times.size
              sum   = task_log_times.inject{ |sum, el| sum + el }.to_f
              average = (sum/count).nan? ? 0 : (sum/count)

              center_element = count/2
              median  = count.even? ? (task_log_times[center_element].to_f + task_log_times[center_element+1].to_f)/2 : task_log_times[center_element]

              @data_hash[k] = {sum: sum, average: average, median: median, count: count}
              @largest_sum_time = sum if sum > @largest_sum_time
              @largest_average_time = [average, median].max if [average, median].max > @largest_average_time
            end

            @maximum_vaxis_tick_1 = (roundTo @largest_sum_time.to_i, ( 4 * (10 ** (getOrderOfMagnitude(@largest_sum_time.to_i) - 1)) )).floor
            @maximum_vaxis_tick_2 = (roundTo @largest_average_time.to_i, ( 4 * (10 ** (getOrderOfMagnitude(@largest_average_time.to_i) - 1)) )).floor

          end
        end
      end
    end
  end
end
