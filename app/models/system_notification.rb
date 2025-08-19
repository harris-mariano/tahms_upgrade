class SystemNotification < ApplicationRecord
  include RailsAdminSystemNotification

  belongs_to :target, polymorphic: true
  belongs_to :user

  scope :unread, -> { where(read: false) }

  ERROR_TYPE = 0

  ERROR_TYPE_MAPPING = {
    ERROR_TYPE => :error
  }

  #http://stackoverflow.com/questions/12180690/set-logging-levels-in-ruby-on-rails
  def notification_type_enum
    [[I18n.t("labels.#{ERROR_TYPE_MAPPING[ERROR_TYPE]}"), ERROR_TYPE]]
  end
end
