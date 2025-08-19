module RailsAdminCompany
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        field :name, :string do
          required false
        end
        field :wbd_number, :string do
          required false
        end
      end

      list do
        exclude_fields :deleted_at, :games, :wbd_number
        field :name
      end
    end
  end
end
