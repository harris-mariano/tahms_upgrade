require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminHumanCostMatrix
end

module RailsAdmin
  module Config
    module Actions
      class HumanCostMatrix < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :collection do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :visible? do
          if bindings[:abstract_model].model.to_s == "HumanCost"
            bindings[:controller].can_view?(bindings[:abstract_model].model)
          else
            false
          end
        end

        register_instance_option :http_methods do
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'human_cost_matrix'
        end

        register_instance_option :link_icon do
          'icon-th'
        end

        register_class_option :restrict_branch? do
          true
        end

        register_class_option :permission_key do
          HumanCost.permission_key
        end

        register_class_option :permission_category do
          HumanCost.permission_category
        end

        register_instance_option :controller do
          Proc.new do

            if request.post?
              @human_cost = HumanCost.find(params[:human_cost][:id]) rescue HumanCost.new

              @human_cost.cost = params[:human_cost][:cost]
              if @human_cost.id.nil?
                @human_cost.month = params[:human_cost][:month]
                @human_cost.year = params[:human_cost][:year]
                @human_cost.branch_id = params[:human_cost][:branch_id]
              end

              if @human_cost.valid?
                @human_cost.save!
              end
            else
              date_start = begin
                Date.parse(params[:from])
              rescue
                params[:from] = Date.current.beginning_of_year.strftime("%m/%Y")
                Date.parse(params[:from])
              end

              date_end = begin
                Date.parse(params[:to])
              rescue
                params[:to] = Date.current.strftime("%m/%Y")
                Date.parse(params[:to])
              end

              @date_map    = (date_start..date_end).map{|d| [d.year, d.month]}.uniq.group_by{|g| g[0]}.inject({}){|r, (y, items)| r.merge!({y => items.map{|i| i[1]}})}

              query_map   = @date_map.keys.map{|year| "(#{HumanCost.where(year: year, month: @date_map[year].map{|i| Date::MONTHNAMES[i]}).to_sql})" }.join(" UNION ")

              @branches    = can_access_all_branches? ? Branch.all : Branch.where(id: current_user.branch_id)
              @human_costs = HumanCost.from("(#{query_map}) AS human_costs").group_by(&:branch_id).inject({}) do |results, (y, items)|
                mt_grouped = items.group_by(&:year).inject({}) do |group, (m, costs)|
                  group.merge!({m => costs.group_by(&:month)})
                end
                results.merge!({y => mt_grouped})
              end
            end

            respond_to do |format|
              format.html
              format.js
            end
          end
        end
      end
    end
  end
end
