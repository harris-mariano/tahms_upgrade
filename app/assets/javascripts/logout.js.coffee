enableLogoutLink = () ->
  $('#logout-link').attr "disabled", false

checkIfShowModal = (data) ->
  if data.user_work_log == null || ( data.user_work_log != null && data.user_work_log.id == null)
    $('#logout-link').data("checked", 1).click()
  else
    $("#logout-modal").modal()

checkCurrentWork = (event) ->
  if $('#logout-link').data("checked") == 1
    return true
  else
    $('#logout-link').attr "disabled", true

    work_log_collection = new Tasktimer.Collections.UserWorkLogsCollection()
    work_log_collection.fetchCurrent(reset: true).done(checkIfShowModal).error().always(enableLogoutLink)

    return false

beforePageUnloadCheck = (event) ->
  work_logs = if Tasktimer.Views.Initialized? && Tasktimer.Views.Initialized.UserWorkLogs.IndexView? then Tasktimer.Views.Initialized.UserWorkLogs.IndexView.collection else new Tasktimer.Collections.UserWorkLogsCollection()
  result    = work_logs.fetchCurrent(reset: true, async: false)

  if result.status == 200 && result.responseJSON.user_work_log? && result.responseJSON.user_work_log.id? && result.responseJSON.user_work_log.work_start? && result.responseJSON.user_work_log.work_end == null
    return I18n.t("messages.work_undone_yet")

checkLinkValid = (event) ->
  target = this

  if target.dataset? && target.dataset.remote == true
    window.onbeforeunload = beforePageUnloadCheck
  else
    if $(target).attr('href') == null || typeof $(target).attr('href') is "undefined" || $(target).attr('href') == '#'
      if target.tagName == "A"
        window.onbeforeunload = beforePageUnloadCheck
      else if target.tagName == "FORM"
        window.onbeforeunload = null
    else
      if target.hostname == location.hostname
        window.onbeforeunload = null
      else
        window.onbeforeunload = beforePageUnloadCheck

$ ->
  window.onbeforeunload = beforePageUnloadCheck

  $('#logout-link').on 'click', checkCurrentWork
  $('a, button').click(checkLinkValid)
  $('form').submit(checkLinkValid)
