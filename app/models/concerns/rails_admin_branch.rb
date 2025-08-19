module RailsAdminBranch
  extend ActiveSupport::Concern

  included do
    rails_admin do
      list do
        exclude_fields :created_at, :updated_at, :users, :human_costs, :games, :sub_categories
      end

      show do
        exclude_fields :deleted_at, :human_costs, :games, :sub_categories
      end

      edit do
        exclude_fields :created_at, :updated_at, :users, :human_costs, :games, :sub_categories
      end

      export do
        exclude_fields :human_costs, :games, :sub_categories, :created_at, :updated_at
      end
    end
  end
end
