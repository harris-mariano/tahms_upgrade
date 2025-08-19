module UserLoggable
  extend ActiveSupport::Concern

  included do
    around_filter :record, only: :create
  end

  def record
    start_log_recording

    begin
      yield
    ensure
      end_log_recording
    end
  end

  def log(type, item)
    case type
    when :debug
      debug_log(item)
    when :info
      info_log(item)
    else
    end
  rescue
    nil
  end

  def debug_log(item)
    Rails.logger.debug(item)
  end

  def info_log(item)
    Rails.logger.info(item)
  end

  def start_log_recording
    Rails.logger.start_recording

    info_log("#{request.method} Request from #{request.remote_ip} for #{request.env['PATH_INFO']}")
    debug_log(params)
  end

  def end_log_recording
    if @recorded_log_target
      recorded_logs = Rails.logger.recorded_logs

      SystemNotification.create({
        notification_type: SystemNotification::ERROR_TYPE,
        target: @recorded_log_target,
        details: recorded_logs.join,
        message_key: 'messages.log_caught_an_error',
        user_id: current_user.id
      })
    end

    Rails.logger.end_recording
  end
end