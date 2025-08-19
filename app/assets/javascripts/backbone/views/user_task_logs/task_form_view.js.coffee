Tasktimer.Views.UserTaskLogs ||= {}

class Tasktimer.Views.UserTaskLogs.TaskForm extends Backbone.View
  error_template: JST["backbone/templates/user_task_logs/errors"]
  comment_template: JST["backbone/templates/user_task_logs/comment_expanded"]
  el: "#task-form-panel"
  window.notification_count =  0
  window.notification_limit = 6

  events:
    'change input.compounded-select': 'changeData'
    'change #game-team-toggle': 'checkToggled'
    'keydown #user_task_log_count': 'restrictTyping'
    'keydown #user_task_log_comment': 'reCalculateHeight'
    'keyup #user_task_log_comment': 'reCalculateHeight'
    'focus #user_task_log_comment': 'reCalculateHeight'
    'focusout #user_task_log_comment': 'reCalculateHeight'
    'keyup #user_task_log_count': 'validateInput'
    'click #btn-task-action': 'actionButtonClicked'
    'click .refresh': 'fetchCurrent'


  initialize: () =>
    @work_log = @model.get("user_work_log")
    @model.on('change:id', @render, this)
    @work_log.on("change:id", @workChanged)
    @notification_popup_timeout = null

    $(@el).hide()
    $(@el).removeClass("hidden")


  setWorkEndable: () =>
    Tasktimer.Views.Initialized.UserWorkLogs.IndexView.enableDisableButton(@model.get("id")? && @model.get("task_start")? && !@model.get("task_end")?)
    clearTimeout(@notification_popup_timeout) if !Tasktimer.Views.Initialized.UserWorkLogs.IndexView.model.attributes.work_start

  buildSimpleSelect: (event) ->
    target = $(this)

    target.select2
      width: '99%'
      data: () =>
        source    = $(this)
        raw_data  = source.data("items")
        data      = raw_data

        if source.data("change-trigger")?
          trigger = $("##{source.data("change-trigger")}")
          data    = raw_data[trigger.val()]

        if $(this).is(':enabled') && $("##{source.data("toggler")}:not(:checked)").length
          toggler = $("##{source.data("toggler")}:not(:checked)")
          data    = _.filter data, (i) -> return toggler.data('items').indexOf(i.id) >= 0

        data = [] if data == null || data == undefined

        return { results: data }

    # $('#user_task_log_category_id').data("select2").focusser.focus() if $('#user_task_log_category_id').data("select2")?


  findSelectables: () =>
    _.each $(@el).find('.simple-select'), (item) =>
      item.addEventListener("buildSelect", @buildSimpleSelect, false)
      item.dispatchEvent(new CustomEvent("buildSelect"));

    $('input.compounded-select').trigger("change")


  setUpValue: () =>
    _.each ["category_id", "action_id", "game_id", "comment", "count"], (key) =>
      $(@el).find("#user_task_log_#{key}").val(@model.get(key))


  setupButton: () =>
    action_button = $(@el).find('#btn-task-action')

    if @model.get("id")?
      action_button.text(I18n.t('actions.end_task'))
    else
      action_button.text(I18n.t('actions.start_task'))

    action_button.prop("disabled", false);
    action_button.removeClass("hidden")


  whichEnabled: () =>
    _.each ['category_id', 'game_id', 'action_id', 'comment', 'count'], (item) ->
      target = $("#user_task_log_#{item}")

      if target.data("trigger-required") == true
        trigger = $("##{target.data("change-trigger")}")
        target.prop("disabled", Object.keys(target.data("items")).indexOf(trigger.val()) == -1)
      else
        target.prop("disabled", !target.hasClass("select"))

    $("#user_task_log_comment, #user_task_log_count").prop("disabled", false) if @model.get("id")?

    $('#game-team-toggle').prop("disabled", $('#user_task_log_game_id').prop("disabled"))

    if @model.get("id")? && !$('#user_task_log_game_id').prop("disabled")
      source  = $('#user_task_log_game_id')
      data    = source.data("items")[$("##{source.data("change-trigger")}").val()]
      toggler = $("##{source.data("toggler")}")

      if data.length > 0 && @model.get("game_id")?
        if toggler.data('items').indexOf(@model.get("game_id")) == -1
          toggler.attr("checked", true)
        else
          toggler.attr("checked", false)
      else
        toggler.attr("checked", false)


  setUpTaskTimer: () =>
    if @model.get("id")? && @model.get("task_start")? && !@model.get("task_end")?
      difference  = Math.floor((Date.now() - (new Date(@model.get("task_start"))).getTime()) / 1000)
      string_diff = @toDurationString(difference)

      $(@el).find("#current-task-timer").html(string_diff)

      now       = new Date()
      next      = new Date(now.getFullYear(), now.getMonth(), now.getDate(), now.getHours(), now.getMinutes(), now.getSeconds() + 1, 0)
      duration  = next - now

      setTimeout(@setUpTaskTimer, duration)
    else
      $(@el).find("#current-task-timer").html("")


  setupClassNames: () =>
    $(@el).find("input").addClass("mousetrap")


  setupFocusMouseTrap: () =>
    Mousetrap.bind "esc", () =>
      document.activeElement.blur()
      $(@el).find('#user-task-log-error-div .close').click()

    Mousetrap.bind "ctrl+shift+r", () =>
      document.activeElement.blur()
      $(@el).find('.refresh').click()

    Mousetrap.bind "shift+enter", () =>
      document.activeElement.blur()
      $(@el).find('#btn-task-action').click()

    $(@el).find('[data-focus]').each (index, element) =>
      combination = if $(element).attr("type") == "checkbox" then "ctrl+shift+#{$(element).data('focus')}" else "ctrl+#{$(element).data('focus')}"

      Mousetrap.unbind(combination)
      Mousetrap.bind(combination, @handleFocusShortcut)


  popupReminder: () =>
    if @model.get("id")? && @model.get("task_start")? && !@model.get("task_end")?
      window.notification_count = 1
      clearTimeout(@notification_popup_timeout)
    else

      if Tasktimer.Views.Initialized.UserWorkLogs.IndexView.hasStarted
        interval    = 1000 * 60 * 5;
        model_start = new Date(@model.get("task_start"))
        flash_error  = new Tasktimer.Views.FlashErrors.ShowView()
        difference  = Math.floor((Date.now() - (model_start).getTime()) / 1000)
        string_diff = @toDurationString(difference)

        clearTimeout(@notification_popup_timeout)

        # flash_error.displayDangerMessage(I18n.t('messages.did_not_start_any_task')) if $(@el).data("reminder") == "started"
        flash_error.showPushNotification(I18n.t("project_title_no_version"), I18n.t('messages.did_not_start_any_task')) if $(@el).data("reminder") == "started"

        $(@el).data("reminder", "started")
        @notification_popup_timeout = setTimeout(@popupReminder, interval)
        window.notification_count += 1 if window.notification_count <= 6
      else
        window.notification_count = 1


  toggledControl: () =>
    $('.toggled-control').each (index, item) =>
      $("##{$(item).data("trigger")}").on("change", @onToggledControlTargetChanged).change()


  handleFocusShortcut: (event, combination) =>
    if combination
      combination_keys = combination.split("+")
      identifier_key   = combination_keys[combination_keys.length - 1]

      prepend = if combination_keys.indexOf("shift") == -1 then "[type!='checkbox']" else "[type='checkbox']"
      target  = $(@el).find("#{prepend}[data-focus=#{identifier_key}]")

      if target?
        $(@el).find("input.select").select2("close")
        document.activeElement.blur()

        if !target.is(":disabled")
          if target.attr('type') == "checkbox"
            target.prop "checked", !target.is(":checked") unless target.is(":disabled")
          else
            if target.hasClass("select")
              target.select2("open")
            else
              target.focus()


  onToggledControlTargetChanged: (event) =>
    $(".toggled-control[data-trigger='#{event.target.id}']").each (index, item) =>
      if item.dataset.expected.toString() == event.target.value.toString()
        $(item).show()
      else
        $(item).hide()


  reCalculateHeight: (event) =>
    extra_line = if document.activeElement == event.target then 20 else 2
    $(event.target).css 'height', "1px"
    $(event.target).css 'height', "#{event.target.scrollHeight + extra_line}px"


  changeData: (event) =>
    trigger = $(event.target)

    if trigger.is("input")
      $("input[data-change-trigger=#{trigger.prop('id')}]").each (index, item)=>
        results = $(item).data("select2").opts.data().results

        $(item).val("").change() if _.select(results, {id: parseInt($(item).val())}).length == 0
        @whichEnabled()


  restrictTyping: (event) ->
    key = event.keyCode || event.charCode

    event.target.dataset.previous = event.target.value || 1

    if (key == 8 || key == 46)
      return "#{event.target.value}".length > 1
    else
      return if _.indexOf([13, 16, 37, 38, 39, 40], key) > -1 then true else $.isNumeric(String.fromCharCode(event.which))


  validateInput: (event) ->
    event.target.value = event.target.dataset.previous || 1 if event.target.value == "" || !event.target.checkValidity()


  setCurrent: (event) =>
    console.log(event)
    # @model = @collection.getCurrentTaskLog()
#     @model.trigger('change:id')

  fetchCurrent: (event) =>
    @createOverlay($(@el))
    @collection.fetchCurrent(reset: true).success(@setCurrent).always(@afterAnimatedBlinds)


  checkToggled: (event) =>
    trigger = $(event.target)
    target  = $("##{trigger.data('toggled')}")
    results = target.data("select2").opts.data().results

    target.val("").change() if _.select(results, {id: parseInt(target.val().toString())}).length == 0


  resetCollection: (event) =>
    $('#user_task_log_comment').attr("style", null)
    @collection.getPaginated() if $('#user-task-logs-history-toggle').data("state") == "open"
    Tasktimer.Views.Initialized.UserWorkLogs.IndexView.collection.fetchCurrent({reset: true})
    $('#user_task_log_category_id').data("select2").focusser.focus()


  actionButtonClicked: (event) =>
    event.preventDefault()
    event.stopPropagation()

    if !event.target.disabled
      event.target.disabled = true
      @createOverlay($(@el))

      $(@el).find('#user-task-log-error-div').hide 100, ->
        $(this).remove()

      if @model.get("id")? && @model.get("task_start")? && !@model.get("task_end")?
        # end task
        attributes =
          category_id: $('#user_task_log_category_id').val()
          comment: $('#user_task_log_comment').val()
          count: $('#user_task_log_count').val()
          action_id: $('#user_task_log_action_id').val()
          game_id: $('#user_task_log_game_id').val()

        @model.set(attributes)
        valid = @model.endTask(reset: true)
        valid.error(@onErrorSave).success(@resetCollection).always(@afterActionButtonClicked) if valid
      else
        # create task
        attributes =
          category_id: $('#user_task_log_category_id').val()
          action_id: $('#user_task_log_action_id').val()
          game_id: $('#user_task_log_game_id').val()

        @model.set(attributes)
        valid = @model.save()

        valid.error(@onErrorSave).always(@afterActionButtonClicked) if valid

    return false


  afterActionButtonClicked: () =>
    @removeOverlay($(@el))
    $('#btn-task-action').attr('disabled', false)

  onErrorSave: (error) =>
    if error.status == Tasktimer.Constants.ResponseCodes.VALIDATION_FAILED || error.status == Tasktimer.Constants.ResponseCodes.UNAUTHORIZED
      errors = error.responseJSON
      er_div = $(@error_template())

      $(@el).find(".refresh").click() if Object.keys(errors).indexOf("id") >= 0

      if Object.keys(errors).length > 0
        $(@el).append er_div

        er_div.hide()
        er_div.removeClass("hidden")

        list = $('<dl>').addClass("dl-horizontal")

        $.each Object.keys(errors), (index, item)->
          key  = $('<dt>').addClass("key-#{item}").text(I18n.t("activerecord.attributes.user_task_log.#{item}", {count: 1}))

          list.append(key)

          $.each errors[item], (i, value)->
            value = $('<dd>').text(value)
            list.append(value)

        er_div.find('.alert').append list
        er_div.show 200

    else if error.status == Tasktimer.Constants.ResponseCodes.WORKLOG_NONEXISTENT
      flash_error = new Tasktimer.Views.FlashErrors.ShowView()
      flash_error.displayErrors(error.responseJSON)

      @work_log.clearModel()
    else if error.status == Tasktimer.Constants.ResponseCodes.NOT_FOUND
      Tasktimer.Views.Initialized.UserWorkLogs.IndexView.collection.fetchCurrent(reset: true).always () =>
        flash_error = new Tasktimer.Views.FlashErrors.ShowView()
        flash_error.displayErrors(user_task_logs: [I18n.t('messages.action_has_already_completed', action: I18n.t('labels.task'))])

    @resetCollection()


  workChanged: (event) =>
    @work_log = @model.get("user_work_log")
    @model.set "user_work_log_id", @work_log.get("id")
    @render()


  afterAnimatedBlinds: (event) =>
    @removeOverlay($(@el))


  render: =>
    @createOverlay($(@el))
    @setUpValue()


    if @model.get("user_work_log_id")?
      @setupButton()
      @findSelectables()
      @setUpTaskTimer()
      @toggledControl()
      $(@el).data("reminder", null)
      @popupReminder()
      window.notification_count = 1

      @whichEnabled()
      $(@el).show "blind", 300, @afterAnimatedBlinds
    else
      clearTimeout(@notification_popup_timeout)
      window.notification_count = 1
      $(@el).hide "blind", 300, @afterAnimatedBlinds

    @setupClassNames()
    @setupFocusMouseTrap()
    @setWorkEndable()

    if @model.get("id")?
      $(@el).find('#user_task_log_count').focus()
    else
      $('#user_task_log_category_id').select2('focus')

    return this
