module RailsAdminHumanCost
  extend ActiveSupport::Concern

  included do
    rails_admin do
      list do
        exclude_fields :created_at, :updated_at
      end

      edit do
        exclude_fields :created_at, :updated_at
      end

      export do
        exclude_fields :created_at, :updated_at
      end
    end
  end
end
