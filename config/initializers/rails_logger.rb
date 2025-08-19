module LogRecorder
  RECORD_LIMIT = 1_000

  def started_recording?
    Thread.current[:buffers].is_a?(Array)
  end

  def start_recording
    Thread.current[:buffers] = []
    started_recording?
  end

  def recorded_logs
    Thread.current[:buffers]
  end

  def end_recording
    Thread.current[:buffers] = nil
    !started_recording?
  end

  def add(*args)
    if started_recording?
      buffer_severity = args[0] || UNKNOWN
      buffer_progname = args[1] || @progname
      buffer_message  = if args[2].nil?
        if block_given?
          yield
        else
          buffer_progname = @progname
          buffer_progname
        end
      else
        args[2]
      end

      formatted_message = format_message(format_severity(buffer_severity), Time.now, buffer_progname, buffer_message)

      add_log_record("#{Time.now} -- #{format_severity(buffer_severity).rjust(5, ' ')} | #{formatted_message}")
    end

    super
  end

  private
  def add_log_record(item)
    return if Thread.current[:buffers].last == item
    Thread.current[:buffers] = (Thread.current[:buffers] + [item]).last(RECORD_LIMIT) if started_recording?
  end
end

Rails.logger.class.prepend(LogRecorder)
