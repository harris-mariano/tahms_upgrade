module RailsAdminSystemNotification
  extend ActiveSupport::Concern

  included do
    rails_admin do
      configure :details do
        pretty_value do
          bindings[:view].ansi_to_html(%{<pre><code>#{CGI::escapeHTML(bindings[:object].details)}</code></pre>}).html_safe
        end
      end

      list do
        scopes [:unread, nil]

        field :id
        field :notification_type do
          filterable false

          pretty_value do
            I18n.t("labels.#{SystemNotification::ERROR_TYPE_MAPPING[bindings[:object].notification_type]}")
          end
        end
        field :summary do
          pretty_value do
            I18n.t(bindings[:object].message_key)
          end
        end
        field :created_at
        field :updated_at
      end

      show do
        field :id
        field :notification_type do
          pretty_value do
            I18n.t("labels.#{SystemNotification::ERROR_TYPE_MAPPING[bindings[:object].notification_type]}")
          end
        end
        field :message_key do
          pretty_value do
            I18n.t(bindings[:object].message_key)
          end
        end
        field :created_at
        field :updated_at
        field :details
      end
    end
  end
end