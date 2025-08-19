class SubCategory < ApplicationRecord
  include RailsAdminSubCategory
  include HasJapaneseNames
  include Orderable

  validates_uniqueness_of :en_name, :ja_name
  validates_presence_of :en_name, :ja_name, :main_category

  belongs_to :main_category
  has_many :user_task_logs, foreign_key: "action_id"

  has_many :branch_sub_categories
  has_many :branches, through: :branch_sub_categories

  def self.arranged(branch=nil, *p)
    order         = self.get_order_string(branch)
    default_order = self.get_order_string(nil)

    if order.present?
      self.all.order("field(#{self.table_name}.id,#{order})")
    elsif default_order.present?
      self.all.order("field(#{self.table_name}.id,#{default_order})")
    else
      self.all
    end
  end

  def self.get_order(branch_id=nil, *p)
    join_table_for_order.where(branch_id: branch_id).order(:position)
  end

  def self.clear_order(branch_id=nil, *p)
    join_table_for_order.where(branch_id: branch_id).destroy_all
  end

  def self.label_column(locale)
    "#{locale}_name".to_sym
  end
end
