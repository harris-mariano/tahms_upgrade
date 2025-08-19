Tasktimer.Views.UserWorkLogs ||= {}

class Tasktimer.Views.UserWorkLogs.IndexView extends Backbone.View
  modal_template: JST["backbone/templates/user_work_logs/modals"]
  el: "#work-log-details"

  events:
    'click #btn-work-action': 'actionButtonClicked'
    'click #modal-action-continue': 'continueClicked'

  flash_error: null


  initialize: () =>
    $(@el).append @modal_template() if $(@el).find('#work-modal').length == 0
    @model.on('change:id', @render, this)
    @collection.on('change', @setUpAverageTimesCollection, this)

    @flash_error = new Tasktimer.Views.FlashErrors.ShowView()


  # == BEGIN SETUP

  # Set button text: start or end work
  setUpActionButtons: (event) =>
    action_button = $(@el).find('#btn-work-action')

    if !@model.get("id")? || (@model.get("id")? && @model.get("work_end")?)
      action_button.text(I18n.t('actions.start_work')).data("purpose", "start-work")
      @enableDisableButton(false)
    else
      action_button.text(I18n.t('actions.end_work')).data("purpose", "end-work")

    action_button.removeClass("hidden").show()

  setUpWorkLogInfo: () =>
    if @model.get("work_start")? && !@model.get("work_end")?
      start = moment.parseZone(@model.get("work_start")).format('LL HH:mm:ss')

      $('#work-log-information').text("#{I18n.t("labels.work_started_at")}: #{start}")
    else
      $('#work-log-information').text('')

    $('#work-log-information').data("worklogs", @collection.work_log_count)


  setUpAverageTimesCollection: () =>
    $("#user_work_log_yesterday_team_average").text(@toDurationString(@collection.yesterday_team_average || 0))
    $("#user_work_log_yesterday_user_average").text(@toDurationString(@collection.yesterday_user_average || 0))
    $("#user_work_log_today_user_average").text(@toDurationString(@collection.today_user_average || 0))
    $('#work-log-information').data("worklogs", @collection.work_log_count || 0)


  setUpTimer: () =>
    if @model.get("work_start")? && !@model.get("work_end")?
      start   = new Date(@model.get("work_start"))
      current = new Date()

      difference  = Math.floor((current.getTime() - start.getTime()) / 1000)
      string_diff = @toDurationString(difference)

      $(@el).find("#current-work-timer").html(string_diff)

      # To synchronize with system clock
      now       = new Date()
      next      = new Date(now.getFullYear(), now.getMonth(), now.getDate(), now.getHours(), now.getMinutes(), now.getSeconds() + 1, 0)
      duration  = next - now

      setTimeout(@setUpTimer, duration)
    else
      $(@el).find("#current-work-timer").html("")


  # == END SETUP


  # == START EVENT ACTION

  actionButtonClicked: (event) =>
    work_modal = $(@el).find('#work-modal')

    @createOverlay(work_modal)
    @setUpWorkModal()
    @removeOverlay(work_modal)


  continueClicked: () =>
    $(@el).find('.loading-on-top').removeClass("hidden")

    switch $(@el).find('#modal-action-continue').data("purpose")
      when "create" then @model.save(reset: true).error(@errorHappened).always(@hideLoadingDiv) # START WORK
      when "end" then @endWork()
      when "reload" then @collection.fetchCurrent(reset: true)
      else console.log "Cannot determine purpose"

  endWork: (event) =>
    $(@el).find('.loading-on-top').removeClass("hidden")

    params =
      reset: true

    params.data = $.param({ force: 1}) if event?

    @model.endWork(params).success(@setUpAverageTimesResponse).error(@errorHappened).always(@hideLoadingDiv)

  # == END EVENT ACTION

  ssetUpAverageTimesResponse: (response) =>
    if response.status == 200 && response.responseJSON.average_work?
      _.each Object.keys(response.responseJSON.average_work), (item) =>
        $("#user_work_log_#{item}").text(response.responseJSON.average_work[item])


  setUpWorkModal: () =>
    if @model.get("id")?
      if @model.get("work_end")?
        @setUpModalForStartWork()
      else
        @setUpModalForEndWork()
    else
      @setUpModalForStartWork()

    $(@el).find('#btn-work-action').removeClass("hidden").prop( "disabled", false )
    $(@el).find('#modal-action-continue').show()


  setUpModalForStartWork: () =>
    message = if $('#work-log-information').data("worklogs") > 0
      "#{I18n.t('messages.already_ended_number_of_work', {count: parseInt($('#work-log-information').data("worklogs"))})} #{I18n.t('messages.start_new_one_prompt')}"
    else
      I18n.t('messages.ready_for_work_prompt')

    $(@el).find('#work-modal-title').text(I18n.t('actions.start_work'))
    $(@el).find('#work-modal-message').text(message)
    $(@el).find('#modal-action-continue').text(I18n.t('actions.start_work'))
    $(@el).find('#btn-work-action').text(I18n.t('actions.start_work'))
    $(@el).find('#modal-action-continue').data("purpose", "create")
    $(@el).find('#modal-action-cancel').text(I18n.t("actions.cancel"))


  setUpModalForEndWork: () =>
    $(@el).find('#work-modal-title').html(I18n.t('actions.end_work'))
    $(@el).find('#work-modal-message').html(I18n.t('messages.end_work_prompt'))
    $(@el).find('#modal-action-continue').text(I18n.t('actions.end_work'))
    $(@el).find('#modal-action-continue').data("purpose", "end")
    $(@el).find('#modal-action-cancel').text(I18n.t("actions.cancel"))
    $(@el).find('#btn-work-action').text(I18n.t('actions.end_work'))


  errorHappened: (error) =>
    @collection.fetchCurrent(reset: true).always () =>
      if error.status == CONSTANTS.RESPONSE_CODES.ASSOCIATION_UNENDED
        @flash_error.displayDangerMessage(error.responseJSON.user_task_logs[0])
      else
        @flash_error.displayErrors(error.responseJSON)


  enableDisableButton: (flag) =>
    $(@el).find('#btn-work-action').prop("disabled", flag)


  hideLoadingDiv: () =>
    $(@el).find('.loading-on-top').addClass("hidden")


  hasStarted: () =>
    return @model.get("work_start")? && !@model.get("work_end")?


  render: =>
    @flash_error.clear()
    @setUpActionButtons()
    @setUpWorkLogInfo()
    @setUpTimer()
    @setUpAverageTimesCollection()
    @hideLoadingDiv()

    return this
