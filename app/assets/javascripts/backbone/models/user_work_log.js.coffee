class Tasktimer.Models.UserWorkLog extends Backbone.Model
  paramRoot: 'user_work_log'
  url: '/api/user_work_logs'

  defaults:
    work_start: null
    work_end: null
    user_id: null


  endWork: (opts) =>
    url     = "#{@url}/#{this.get("id")}/end_work"
    options =
      url: url
      type: 'POST'

    response = Backbone.sync.call this, Tasktimer.Models.UserWorkLog, this, _.extend(options, opts)

    response.complete(@reloadFromResponse) if opts.reset == true

    return response


  clearModel: () =>
    response = _.extend(@defaults, {id: null})
    @set(response)

  reloadFromResponse: (e) =>
    if e.status == 200
      response = _.extend(@defaults, {id: null})
      @set(response)

    @trigger("change")


# WorkLog Collection =========================================================
class Tasktimer.Collections.UserWorkLogsCollection extends Backbone.Collection
  model: Tasktimer.Models.UserWorkLog
  url: '/api/user_work_logs'

  yesterday_team_average: 0
  yesterday_user_average: 0
  today_user_average: 0

  current_work_log: new Tasktimer.Models.UserWorkLog()

  getCurrentWorkLog: () =>
    @current_work_log = new Tasktimer.Models.UserWorkLog() if !@current_work_log?

    return @current_work_log

  setAverage: (work_average) =>
    @yesterday_team_average = work_average.yesterday_team_average
    @yesterday_user_average = work_average.yesterday_user_average
    @today_user_average     = work_average.today_user_average
    @work_log_count         = work_average.work_log_count

  onCompleteFetchCurrent: (event) =>
    if event.status == 200
      @setAverage(event.responseJSON.average_work)

      if event.responseJSON.user_work_log?
        @getCurrentWorkLog().set(event.responseJSON.user_work_log).trigger("change")
      else
        @getCurrentWorkLog().clearModel().trigger("change")

      @trigger("change")

  fetchCurrent: (opts) =>
    opts    = opts || {}
    url     = @url + "/current"
    options =
      url: url
      type: 'GET'

    response = Backbone.sync.call this, Tasktimer.Collections.UserWorkLogsCollection, this, _.extend(options, opts)

    response.complete(@onCompleteFetchCurrent) if opts.reset == true

    return response
