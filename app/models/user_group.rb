class UserGroup < ApplicationRecord
  include RailsAdminUserGroup
  validates :name, presence: true, uniqueness: true

  has_many :users, :dependent => :restrict_with_error
  has_many :permissions, dependent: :delete_all, inverse_of: :user_group
  belongs_to :locked_by, class_name: User.name, foreign_key: :locked_by_id

  accepts_nested_attributes_for :permissions, :reject_if => :all_blank

  def as_json(options={})
    super({include: {users: {only: [:name]}}}.merge(options))
  end

  def find_or_build_permissions!
    self.permissions(true) unless self.permissions.loaded?

    list_lookup = {
      Permission::MODEL_CATEGORY => Permission::MODELS,
      Permission::ADMIN_CATEGORY => Permission::ADMINS,
      Permission::FRONT_CATEGORY => Permission::FRONTS
    }

    list_lookup.each do |category, keys|
      keys.each do |key|
        unless permissions.find{|pn| pn.category == category && pn.key.to_s == key.to_s }
          self.permissions.build(category: category, key: key)
        end
      end
    end

    self.permissions.select{|p| p.key.to_s.in?(list_lookup[p.category].map(&:to_s)) }.sort_by{ |p| p.category }
  end

  class << self
    def permission_key
      :permission_settings
    end

    def permission_category
      Permission::ADMIN_CATEGORY
    end
  end
end
