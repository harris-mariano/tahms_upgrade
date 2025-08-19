class Branch < ApplicationRecord
  include RailsAdminBranch

  has_many :users
  has_many :human_costs

  has_many :branch_games
  has_many :games, through: :branch_games
  has_many :branch_sub_categories
  has_many :sub_categories, through: :branch_sub_categories

  validates_uniqueness_of :name
  validates_presence_of :name
end
