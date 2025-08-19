class Tasktimer.Models.UserTaskLog extends Backbone.Model
  paramRoot: 'user_task_log'
  url: '/api/user_task_logs'

  defaults:
    action_id: null
    game_id: null
    task_start: null
    task_end: null
    comment: ""
    count: 1

  toDateTask: (property) =>
    return (new Date(@get(property)))

  duration: () =>
    task_start  = new Date(@get("task_start"))
    task_end    = new Date(@get("task_end"))
    count       = parseInt(@get("count") || 1)

    duration_int = Math.floor(((task_end.getTime() - task_start.getTime()) / 1000) / count);

    return duration_int


  endTask: (opts) =>
    url     = "#{@url}/#{this.get("id")}/end_task"

    @save null,
      url: url
      type: 'POST'
      complete: @resetSelfData

  resetSelfData: (e) =>
    if e.status == 200
      response = _.extend(@defaults, {id: null})
      @set(response)

class Tasktimer.Collections.UserTaskLogsCollection extends Backbone.Collection
  model: Tasktimer.Models.UserTaskLog
  url: '/api/user_task_logs'

  total_count: 0
  total_pages: 0
  current_page: 1

  editable: false

  current_task_log: new Tasktimer.Models.UserTaskLog()

  getCurrentTaskLog: () =>
    @current_task_log = new Tasktimer.Models.UserTaskLog() if !@current_task_log?

    return @current_task_log


  deleteItem: (id) =>
    model = @get(id)

    model.destroy
      url: "#{@url}/#{model.get("id")}"
      success: (model, response) =>
        @getPaginated()


  getPaginated: (opts) =>
    opts = opts || {}

    if opts.data?
      opts.data.page = @current_page unless opts.data.page?
    else
      opts.data = {page: @current_page}

    result = @fetch(opts)

    result.success (response) =>
      @total_count = response.total_count
      @total_pages = response.total_pages
      @current_page = response.current_page
      @editable = response.editability
      @reset(response.result)

    return result

  onCompleteFetchCurrent: (event) =>
    if event.status == 200
      @getCurrentTaskLog().set(event.responseJSON).trigger("change")
      @trigger("change")

  fetchCurrent: (opts) =>
    opts    = opts || {}
    url     = @url + "/current"
    options =
      url: url
      type: 'GET'

    response = Backbone.sync.call this, Tasktimer.Collections.UserTaskLogsCollection, this, _.extend(options, opts)

    response.complete(@onCompleteFetchCurrent) if opts.reset == true

    return response
