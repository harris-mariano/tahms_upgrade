require Rails.root.join('lib', 'paper_trail_where.rb')

PaperTrail.config.track_associations = true

PaperTrail::Version.module_eval do
  def permission_category
    item.permission_category rescue nil
  end

  def permission_key
    item.permission_key rescue nil
  end

  def message
    @message = event
    changeset.present? ? @message + ' [' + changeset.to_a.collect { |c| c[0] + ' = ' + c[1][1].to_s }.join(', ') + ']' : @message
  end
end

PaperTrail::Version.include(TaskTimerPatch::PaperTrailVersionConcern)