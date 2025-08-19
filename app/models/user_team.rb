class UserTeam < ApplicationRecord
  include RailsAdminUserTeam

  has_many :users
  has_and_belongs_to_many :games

  # accepts_nested_attributes_for :games, :allow_destroy => true
  attr_accessor :games_ids

  validates_uniqueness_of :name
  validates_presence_of :name

  # scope: teams with members
end
