class Permission < ApplicationRecord
  EXCLUDED_ACTIONS = [:index, :dashboard, :new, :export, :bulk_delete, :show, :edit, :delete, :history_index, :history_show, :set_order]
  EXCLUDED_MODELS  = [UserGroup, SystemNotification]

  BRANCHING_MODELS  = [SubCategory, Game, HumanCost, User, UserTaskLog, UserWorkLog]

  MODEL_OBJECTS = RailsAdmin::Config.visible_models({}).map(&:abstract_model).map(&:model).reject{|m| m.in?(EXCLUDED_MODELS) }
  ADMIN_OBJECTS = RailsAdmin::Config::Actions.all.select{|a| a.root?}
  FRONT_OBJECTS = [
    MainController,
    UserTaskLogsController,
    ManualsController,
    WorkStatusesController,
    TimezonesController,
    LocalesController
  ]

  MODELS = MODEL_OBJECTS.map(&:permission_key).uniq
  ADMINS = ADMIN_OBJECTS.map(&:permission_key).uniq
  FRONTS = FRONT_OBJECTS.map(&:permission_key).uniq

  # page type: model pages, admin pages, front pages
  MODEL_CATEGORY = 0
  ADMIN_CATEGORY = 1
  FRONT_CATEGORY = 2

  UNEDITABLE = %w(
    ManualsController
    WorkStatusesController
    user_ranks
    branch_time_graph
    accomplishment_statistics
    game_statistics
    sub_category_statistics
    customer_cost_graph
    user_today_status
    work_logs_ratio
    work_log_tsv
  )

  # permit types
  READ_PERMIT = 0
  EDIT_PERMIT = 1
  HIDE_PERMIT = 2

  belongs_to :user_group, inverse_of: :permissions

  validates :user_group, presence: true
  validates :permit, inclusion: {in: [READ_PERMIT, EDIT_PERMIT, HIDE_PERMIT]}, presence: true
  validates :category, inclusion: {in: [MODEL_CATEGORY, ADMIN_CATEGORY, FRONT_CATEGORY]}, presence: true
  validates :key, inclusion: {in: [MODELS, ADMINS, FRONTS].flatten.map(&:to_s) }, presence: true

  validates_uniqueness_of :key, :scope => [:category, :user_group_id]

  after_initialize do
    self.permit = HIDE_PERMIT if self.permit.nil?
    self.access_all_branch = false if self.access_all_branch.nil?
  end

  def branchable?
    permission_item.restrict_branch?
  end

  def permission_item
    category == ADMIN_CATEGORY ? RailsAdmin::Config::Actions.find(key.to_sym) : key.constantize
  end

  def self.build_permission(item, user_group_id, permit = HIDE_PERMIT, branch_all_access = false)
    Permission.new(
      category: item.permission_category,
      key: item.permission_key,
      user_group_id: user_group_id,
      permit: permit,
      access_all_branch: branch_all_access
    )
  end

  def self.create_permission(item, user_group_id, permit = HIDE_PERMIT, branch_all_access = false)
    permission = self.build_permission(item, user_group_id, permit, branch_all_access)
    permission.save
    permission
  end
end
