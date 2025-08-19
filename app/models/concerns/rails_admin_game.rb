module RailsAdminGame
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        field :name, :string do
          required false
        end
        field :company do
          required false
          help false
        end
        field :oss_number, :string do
          required false
        end
      end

      show do
        exclude_fields :deleted_at, :user_task_logs, :branches
      end

      list do
        exclude_fields :deleted_at, :created_at, :updated_at, :user_task_logs, :branches, :oss_number
        field :name

        field :company do
          visible false
          filterable false
        end
        field :company_id, :enum do
          enum do
            Company.all.collect{|u| [u.name, u.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].company
          end
        end
      end

      export do
        exclude_fields :user_task_logs, :branches
      end
    end
  end
end
