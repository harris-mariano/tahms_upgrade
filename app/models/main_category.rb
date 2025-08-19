class MainCategory < ApplicationRecord
  include RailsAdminMainCategory
  include HasJapaneseNames

  validates_uniqueness_of :en_name, :ja_name
  validates_presence_of :en_name, :ja_name
  has_many :sub_categories
  has_many :user_task_logs, through: :sub_categories

  DEFUALT_CATEGORIES = ['WORK', 'ETC', 'REST']

  def self.label_column(locale)
    "#{locale}_name".to_sym
  end
end
