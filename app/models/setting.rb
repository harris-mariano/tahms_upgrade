class Setting < ApplicationRecord
  SETTINGS = {
    auto_end_time: { default_value: 10_800 },
    game_order: { default_value: nil },
    sub_category_order: { default_value: nil },
    edit_time_lock: { default_value: 3.minutes }
  }

  ADMIN_TIME_SETABLE = [:auto_end_time, :edit_time_lock]

  validates :key, uniqueness: true

  # TODO: Metaprrogram this
  def self.get_auto_end_hours
    self.auto_end_time.to_i / 3600
  end

  def self.get_auto_end_minutes
    (self.auto_end_time.to_i % 3600) / 60
  end

  def self.get_edit_time_lock_hours
    self.edit_time_lock.to_i / 3600
  end

  def self.get_edit_time_lock_minutes
    (self.edit_time_lock.to_i % 3600) / 60
  end

  def self.method_missing m, *args, &block
    return (Setting.find_or_initialize_by(key: m){|setting| setting.value = SETTINGS[m][:default_value] if setting.value.nil? }).value if SETTINGS.keys.include? m
    super
  end

  def self.populate_settings
    SETTINGS.each do |key, options|
      Setting.find_or_create_by(key: key) do |setting|
        setting.value ||= options[:default_value]
      end
    end
    Setting.where.not(key: SETTINGS.keys).delete_all
  end
end
