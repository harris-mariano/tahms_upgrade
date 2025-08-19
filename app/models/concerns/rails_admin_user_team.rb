module RailsAdminUserTeam
  extend ActiveSupport::Concern

  included do
    rails_admin do
      configure :games do
        inverse_of :user_teams
      end

      edit do
        field :name, :string do
          required false
          help "#{I18n.t('admin.form.required')}."
        end
        field :games
      end

      list do
        exclude_fields :deleted_at, :users
        field :name
      end
    end
  end
end
