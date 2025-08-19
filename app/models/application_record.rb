class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true

  def permission_category
    self.class.permission_category
  end

  def permission_key
    self.class.permission_key
  end

  def restrict_branch?
    self.class.restrict_branch?
  end

  def destroyed?
    if self.paranoid?
      self.deleted?
    else
      super
    end
  end

  def unlocked?
    (self.class.lockable? && locked_at.present?) ? lock_time_remaining.zero? : true
  end

  def lock_time_remaining
    time_remaining = (Setting.edit_time_lock.to_i - (Time.current - locked_at)).to_i.seconds

    time_remaining > 0 ? time_remaining : 0
  end

  def update_one_attribute!(attribute, value)
    self.class.valid_attribute?(attribute, value) ? self.update_attribute(attribute, value) : false
  end

  class << self
    def label_column(locale = nil)
      :name
    end

    def permission_key
      self.name
    end

    def permission_category
      Permission::MODEL_CATEGORY
    end

    def restrict_branch?
      self.in?(Permission::BRANCHING_MODELS)
    end

    def lockable?
      lock_columns = ["locked_at", "locked_by_id"]
      (self.column_names & lock_columns).sort == lock_columns.sort
    end

    def valid_attribute?(attribute, value)
      mock = self.new(attribute => value)
      mock.valid?

      mock.errors[attribute].blank?
    end
  end
end