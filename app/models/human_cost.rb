class HumanCost < ApplicationRecord
  include RailsAdminHumanCost

  belongs_to :branch

  validates :year, presence: true, :numericality => { :greater_than_or_equal_to => 1900 }
  validates :month, presence: true, inclusion: { in: Date::MONTHNAMES.compact}
  validates :cost, :numericality => { :greater_than_or_equal_to => 0, less_than: 10_000_000_000 }
  validate :month_and_year_of_branch_uniqueness, :year_must_be_on_or_before_current
  validates_presence_of :branch

  def year_enum
    (1900..Date.current.year).map{|year| [year, year]}
  end

  def month_enum
    Date::MONTHNAMES.compact.each_with_index.map{|month, index| [I18n.t("date.month_names")[index + 1], month]}
  end

  private

  def year_must_be_on_or_before_current
    current_year = Date.current.year
    unless (1900..current_year) === year
      errors.add(:year, :inclusion)
    end
  end

  def month_and_year_of_branch_uniqueness
    errors.add(:month, "A cost for this period is already present") unless HumanCost.where(month: month, year: year, branch_id: branch_id).where.not(id: id).blank?
  end
end
