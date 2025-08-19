class Tasktimer.Routers.UserWorkLogsRouter extends Backbone.Router
  initialize: (options) ->
    @work_log_collection = new Tasktimer.Collections.UserWorkLogsCollection()
    @task_log_collection = new Tasktimer.Collections.UserTaskLogsCollection()

    @user_work_log = @work_log_collection.getCurrentWorkLog()
    @user_task_log = @task_log_collection.getCurrentTaskLog()

    @user_work_log.set($('#work-log-details').data('user-work-log'))
    @user_task_log.set($('#task-form-panel').data('user-task-log'))
    @user_task_log.set("user_work_log", @user_work_log)

    @work_log_collection.setAverage($('#work-log-details').data('average-work'))
    @task_log_collection.getPaginated()

    Tasktimer.Views.Initialized ||= {}

  routes:
    '': 'index'
    '*notFound': 'index'

  onCompleteGetCurrentWorkLog: (e) =>
    @task_log_collection.fetchCurrent(reset: true) if e.status == 200 && @user_work_log.get("id")? && !@user_work_log.get("work_end")?

  index: ->
    # SETUP START: Work Log View =====
    work_log_view = if Tasktimer.Views.Initialized.UserWorkLogs? && Tasktimer.Views.Initialized.UserWorkLogs.IndexView?
      Tasktimer.Views.Initialized.UserWorkLogs.IndexView
    else
      new Tasktimer.Views.UserWorkLogs.IndexView({model: @user_work_log, collection: @work_log_collection})

    work_log_view.render()
    Tasktimer.Views.Initialized.UserWorkLogs ||= {}
    Tasktimer.Views.Initialized.UserWorkLogs.IndexView = work_log_view
    # SETUP END: Work Log View =====

    # SETUP START: Task Form View =====
    task_form_view = if Tasktimer.Views.Initialized.UserTaskLogs? && Tasktimer.Views.Initialized.UserTaskLogs.TaskForm?
      Tasktimer.Views.Initialized.UserTaskLogs.TaskForm
    else
      new Tasktimer.Views.UserTaskLogs.TaskForm(model: @user_task_log, collection: @task_log_collection)

    task_form_view.render()
    Tasktimer.Views.Initialized.UserTaskLogs ||= {}
    Tasktimer.Views.Initialized.UserTaskLogs.TaskForm = task_form_view
    # SETUP END: Task Form View =====

    # SETUP START: Todays Logs View =====
    task_log_index = if Tasktimer.Views.Initialized.UserTaskLogs? && Tasktimer.Views.Initialized.UserTaskLogs.IndexView?
      Tasktimer.Views.Initialized.UserTaskLogs.IndexView
    else
      new Tasktimer.Views.UserTaskLogs.IndexView(collection: @task_log_collection)

    Tasktimer.Views.Initialized.UserTaskLogs ||= {}
    task_log_index.render()
    Tasktimer.Views.Initialized.UserTaskLogs.IndexView = task_log_index
    # SETUP START END: Todays Logs View =====
