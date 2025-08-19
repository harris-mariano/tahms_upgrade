require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminCustomerCostGraph
end

module RailsAdmin
  module Config
    module Actions
      class CustomerCostGraph < RailsAdmin::Config::Actions::Base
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
          'customer_cost_graph'
        end

        register_instance_option :link_icon do
          'icon-barcode'
        end

        register_class_option :restrict_branch? do
          true
        end

        # TODO: FIx this one
        register_instance_option :controller do
          Proc.new do
            modify_from_to_params!
            branch_parameter_fix!
            params[:scope] = Company.name.underscore if params[:scope].blank?

            @errors = []
            @fields = Admin::HumanCostChart::DEFAULT_FIELDS.dup
            @items  = []
            @scope  = params[:scope].camelize.constantize rescue nil

            start_date   = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime'))
            end_date     = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime'))

            if @errors.empty?
              @actions = SubCategory.all
              @games   = Game.all

              params[:action_id]  = params[:action_id].blank? ? @actions.map(&:id) : (params[:action_id].is_a?(Array) ? params[:action_id] : [params[:action_id]].compact)
              params[:game_id]    = params[:game_id].blank? ? @games.map(&:id) : (params[:game_id].is_a?(Array) ? params[:game_id] : [params[:game_id]].compact)

              condition = {action_id: (@actions.select{|action| params[:action_id].map(&:to_s).include?(action.id.to_s)}), game_id: @games.select{|game| params[:game_id].map(&:to_s).include?(game.id.to_s)}}
              from_time = Date.strptime(params[:from], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.beginning_of_day
              to_time   = Date.strptime(params[:to], I18n.t('admin.misc.filter_date_format_strftime')).in_time_zone.end_of_day
              options   = {add_summary: true, include_log_count: true}
              assoc     = UserTaskLog.reflect_on_association(params[:scope].to_sym)
              items     = @scope.all
              grouping  = assoc.foreign_key.to_sym
              cost_join = "LEFT JOIN human_costs ON human_costs.branch_id = users.branch_id AND YEAR(user_task_logs.task_start) = human_costs.year AND MONTHNAME(user_task_logs.task_end) = human_costs.month"

              unless params[:branch_id].blank?
                condition[:users] ||= {}
                condition[:users][:branch_id] = params[:branch_id]
              end

              unless params[:user_team_id].blank? || params[:user_team_id].to_s == "0"
                condition[:users] ||= {}
                condition[:users][:user_team_id] = params[:user_team_id]
              end

              summary   = UserTaskLog.select("IFNULL(AVG(cost), 0) as cost").joins(:user, params[:scope].to_sym).joins(cost_join).where(condition).work_invalidated(false).summarize(from_time, to_time, [params[:scope].to_sym], options)

              summary_items = Hash[summary.entries.map{|item| [item[grouping.to_s], item]}]

              @objects_hashes = items.inject([]) do |result, item|
                entry = summary_items[item.id].blank? ? {cost: BigDecimal("0"), name: "", no_record: true, log_count: 0, summary_time: BigDecimal("0")} : summary_items[item.id].symbolize_keys

                sum_in_hours = (entry[:summary_time] || BigDecimal("0")) / BigDecimal(Conversions::SECONDS_IN_HOURS.to_s)

                item_name    = entry[:name]
                assign_time  = entry[:summary_time]
                human_cost   = entry[:cost]
                total_cost   = sum_in_hours * human_cost rescue BigDecimal("0")
                total_count  = entry[:log_count]

                ave_cost = total_count <= 0 ? BigDecimal("0") : total_cost / total_count

                if entry[:no_record]
                  result
                else
                  result + [{
                    id: item.id,
                    item_name: item.name,
                    total_cost: total_cost,
                    total_count: total_count,
                    total_duration: assign_time,
                    item_cost: ave_cost
                  }]
                end
              end
            end

            respond_to do |format|
              format.html do
                render @action.template_name, status: (flash[:error].present? ? :not_found : 200)
              end
              format.csv do
                if @errors.empty?
                  stream  = render_to_string(partial: 'cost_csv_format')
                  stream.encode!('shift_jis', {fallback: {"\u00a5" => "Y"}}) if current_user.locale == "ja"
                  prefix  = {Company => "クライアント別", Game => "案件別", SubCategory => "非メール対応：作業別"}
                  csvname = "#{prefix[@scope]}_#{start_date.to_s(:db)}-#{end_date.to_s(:db)}_costs_#{Time.current.to_i}"
                  send_data(stream, :type=>"text/csv",:filename => "#{csvname}.csv")
                else
                  flash[:error] = @errors.join("\n")
                  redirect_to :back
                end
              end
              format.pdf do
                if @errors.empty?
                  @items = @objects_hashes
                  prefix  = {Company => "クライアント別", Game => "案件別", SubCategory => "非メール対応：作業別"}
                  pdfname = "#{prefix[@scope]}_#{start_date.to_s(:db)}-#{end_date.to_s(:db)}_costs_#{Time.current.to_i}"
                  encoding = current_user.locale == 'ja' ? "shift_jis" : "utf8"
                  render pdf: pdfname, layout: "application_pdf.html", disposition: 'attachment', encoding: encoding, show_as_html: params[:show_as_html].present?#, disposition: 'attachment'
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
