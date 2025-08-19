module RailsAdminUser
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        include_fields :user_id, :employee_number, :password, :password_confirmation, :name, :timezone, :locale,  :user_team, :branch
        exclude_fields :id, :password_hash, :password_salt, :reset_password_sent_at, :remember_created_at, :sign_in_count, :current_sign_in_at, :last_sign_in_at, :current_sign_in_ip, :last_sign_in_ip, :user_task_logs, :user_work_logs, :sign_in_detail_hash, :is_permanent, :user_group, :user_group_id

        field :employee_number, :integer do
          html_attributes min: 1, max: 9_999_999, style: "width: 25%;"
          required true
        end

        field :name, :string do
          required false
          help "#{I18n.t('admin.form.required')}."
        end

        field :password do
          help I18n.t('messages.pwd_required_if_changing')
        end

        field :password_confirmation do
          help I18n.t('messages.pwd_required_if_changing')
        end

        field :user_id do
          label User.human_attribute_name :user_id
          help "#{I18n.t('admin.form.required')}."
        end
      end

      list do
        field :employee_number
        field :name
        field :user_id do
          label User.human_attribute_name :login_name
        end
        field :user_team do
          visible false
          filterable false
        end
        field :user_team_id, :enum do
          enum do
            UserTeam.all.collect {|p| [p.name, p.id]}
          end

          pretty_value do
            bindings[:view].list_bindings bindings[:object].send  "user_team"
          end
        end
        field :branch do
          visible false
          filterable false
        end
        field :branch_id, :enum do
          label User.human_attribute_name :branch
          enum do
            Branch.all.collect{|u| [u.name, u.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send  "branch"
          end
        end
        field :timezone
      end

      show do
        exclude_fields :password_hash, :password_salt, :reset_password_sent_at, :reset_password_token, :user_task_logs, :user_work_logs, :sign_in_detail_hash, :is_permanent
      end

      export do
        exclude_fields :created_at, :updated_at, :reset_password_sent_at, :remember_created_at, :current_sign_in_at, :current_sign_in_ip, :last_sign_in_at, :last_sign_in_ip, :deleted_at, :sign_in_detail_hash, :is_permanent, :user_task_logs, :user_work_logs
      end
    end
  end
end
