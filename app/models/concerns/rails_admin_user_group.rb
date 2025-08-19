module RailsAdminUserGroup
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        configure :users do
          partial "association_select_partial"
        end

        field :name, :string do
          required false
          help "#{I18n.t('admin.form.required')}."
        end
        field :users
        field :permissions do
          partial :user_group_permissions
        end
      end

      list do
        exclude_fields :deleted_at, :users
        field :name
      end

      show do
        fields :name, :id, :users
      end

      export do
        exclude_fields :created_at, :updated_at, :locked_at
      end
    end
  end
end
