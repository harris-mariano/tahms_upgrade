module RailsAdminMainCategory
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        exclude_fields :deleted_at, :sub_categories, :user_task_logs
        field :en_name, :string do
          required false
          help false
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
      end

      show do
        exclude_fields :deleted_at, :user_task_logs
        field :en_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
      end

      list do
        exclude_fields :deleted_at, :sub_categories, :user_task_logs
        field :en_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.en"))
        end
        field :ja_name do
          label I18n.t("activerecord.common_attributes.name_lang", lang: I18n.t("labels.ja"))
        end
      end

      export do
        exclude_fields :user_task_logs
      end
    end
  end
end
