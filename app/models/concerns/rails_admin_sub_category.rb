module RailsAdminSubCategory
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        exclude_fields :deleted_at, :user_task_logs, :branches
        field :en_name, :string do
          required false
          help "#{I18n.t('admin.form.required')}."
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name, :string do
          required false
          help "#{I18n.t('admin.form.required')}."
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
      end

      show do
        exclude_fields :deleted_at, :user_task_logs, :branches
        field :en_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
      end

      list do
        exclude_fields :deleted_at, :user_task_logs, :branches
        field :en_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
        field :main_category do
          visible false
          filterable false
        end
        field :main_category_id, :enum do
          enum do
            MainCategory.all.collect{|u| [u.name, u.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send  "main_category"
          end
        end
      end

      export do
        exclude_fields :user_task_logs, :branches
      end
    end
  end
end
