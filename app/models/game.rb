class Game < ApplicationRecord
  include RailsAdminGame
  include Orderable

  belongs_to :company
  has_many :user_task_logs
  has_and_belongs_to_many :user_teams

  has_many :branch_games
  has_many :branches, through: :branch_games

  validates :name, uniqueness: true, presence: true

  before_validation :strip_whitespaces, on: [:create, :update]

  def name_with_company
    "#{name} (#{company.name})"
  end

  def self.arranged(branch=nil, team=nil)
    team_order           = self.get_order_string(team, :user_team_id).presence || Game.includes(:user_teams).where(user_teams: {id: team}).collect(&:id).join(',') if team.present?
    branch_order         = self.get_order_string(branch) if branch.present?
    branch_default_order = self.get_order_string(nil)

    [team_order, branch_order, branch_default_order].each do |ordering|
      if team.present? && ordering.present?
        all_games = (branch_order.presence || branch_default_order.presence) || Game.all.collect(&:id).join(',')
        remaining_games = all_games.split(',') - ordering.split(',')
        ordering = (ordering.split(',') + remaining_games).join(',')
      end

      return self.order("field(#{self.table_name}.id,#{ordering})") if ordering.present?
    end

    return self.all.order(:id)
  end

  def self.get_order(id=nil, group=:branch_id)
    opposite_group = group == :branch_id ? :user_team_id : :branch_id
    join_table_for_order.where(group => id).where(opposite_group => nil).order(:position)
  end

  def self.clear_order(id=nil, group=:branch_id)
    opposite_group = group == :branch_id ? :user_team_id : :branch_id
    join_table_for_order.where(group => id).where(opposite_group => nil).destroy_all
  end

  private

  def strip_whitespaces
    self.name = name.strip rescue nil
  end
end
