job_type :runner, "cd :path && SECRET_KEY_BASE=:secret_key bundle exec rails runner -e :environment ':task' :output"

every 1.minute do
  runner 'UserTaskLog.check_exceeded_time_tasks', :secret_key => ENV['SECRET_KEY_BASE']
  runner 'UserWorkLog.check_for_forced_end', :secret_key => ENV['SECRET_KEY_BASE']
end

every 15.minutes do
  runner 'User.delete_expired_sessions', :secret_key => ENV['SECRET_KEY_BASE']
end

# `whenever -i` to update crontab with above   (for production)
# `whenever -i -s environment='development'`   (for develop)
# `crontab -l`
