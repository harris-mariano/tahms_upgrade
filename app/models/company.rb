class Company < ApplicationRecord
  include RailsAdminCompany

  has_many :games

  validates :name, uniqueness: true, presence: true

  before_validation :strip_whitespaces, on: [:create, :update] 

  private

  def strip_whitespaces
    self.name = name.strip rescue nil
  end
end
