Tasktimer.Views.UserTaskLogs ||= {}

class Tasktimer.Views.UserTaskLogs.IndexView extends Backbone.View
  delete_modal_template: JST["backbone/templates/user_task_logs/delete_modal"]
  comment_modal_template: JST["backbone/templates/user_task_logs/comment_modal"]
  el: "#user-task-logs-history"

  flash_error: null

  events:
    'click .delete-task-log-button': 'askPermissionToDelete'
    'click #modal-action-delete': 'deleteUserTaskLog'
    'click #user-task-logs-history-toggle': 'hideOrShowTable'
    'change #per_page': 'reloadPerPage'

  initialize: () =>
    @setUpToggle()

    @collection.on("reset", @render)
    @flash_error = new Tasktimer.Views.FlashErrors.ShowView()


  setUpModal: () =>
    $(@el).append @comment_modal_template() if $(@el).find('#comment-modal').length == 0
    $(@el).append @delete_modal_template() if $(@el).find('#delete-modal').length == 0

    $(@el).find('#delete-modal').data("task", null).modal({ show: false})

  setUpPagination: () =>
    if @collection.total_pages == 1
      $('#user-task-logs-history-pagination').empty()
    else
      container = $('<div>').addClass('panel-table-pagination').prop('id', 'user-task-logs-history-pagination')

      $('#user-task-logs-history-pagination').replaceWith(container)

      paginator = container.bootpag
        total: @collection.total_pages,
        page: @collection.current_page,
        maxVisible: 10,
        leaps: true,
        firstLastUse: true,
        first: '←',
        last: '→',
        wrapClass: 'pagination',
        activeClass: 'active',
        disabledClass: 'disabled',
        nextClass: 'next',
        prevClass: 'prev',
        lastClass: 'last',
        firstClass: 'first'

      paginator.on "page", @openPage


  setupMousetrap: () =>
    Mousetrap.bind "ctrl+shift+t", () =>
      document.activeElement.blur()
      $(@el).find('#user-task-logs-history-toggle').click()


  openPage: (event, num) =>
    @collection.getPaginated({data: {page: num}}).error( () => @createOverlay($(@el)))


  setCount: () ->
    text = if @collection.total_count == 0
      I18n.t("messages.no_items_found")
    else
      I18n.t("messages.total_records_found", {total: @collection.total_count})

    $(@el).find('#user-task-logs-history-information').text(text)

  setUpToggle: () =>
    table = $(@el).find('#user-task-logs-history-table')

    table.hide()
    table.removeClass("hidden")

  buildTable: () =>
    target = $(@el).find('#user-task-logs-history-body')

    target.empty()

    _.each @collection.models, (model) =>
      tr     = $("<tr>").prop("id", model.get("id"))
      button = $("<button>").prop("class", "delete-task-log-button btn btn-xs btn-danger").prop("id", "task-log-#{model.get("id")}").data("id", model.get("id")).text(I18n.t('actions.delete'))

      button.prop('disabled', !@collection.editable)

      items = [
        (if model.get("game")? then _.escape(model.get("game").name) else ""),
        (if model.get("action")? then _.escape(model.get("action").name) else ""),
        (@toDurationString(model.duration())),
        (@toTimeDuration(model.get("task_start"), model.get("task_end"))),
        (if model.get("count")? then model.get("count") else ""),
        (_.escape(model.get("comment")) || "")
      ]

      _.each items, (item) =>
        tr.append($("<td>").addClass("break-work").append(item))

      tr.children().last().addClass("should-truncate").click @showCommentModal
      tr.append($("<td>").addClass("text-center").append(button))

      target.append tr

  showCommentModal: (event) =>
    trigger = $(event.target)
    comment_modal = $(@el).find('#comment-modal')

    comment_modal.find("#comment-modal-content").html(null).append(trigger.html())
    comment_modal.modal()

  changeToggle: (object) =>
    toggle = $(@el).find('#user-task-logs-history-toggle')
    table  = $(@el).find('#user-task-logs-history-table')

    if table.is(':visible')
      toggle.data("state", "open")
      toggle.find('span').removeClass('glyphicon-plus-sign').addClass('glyphicon-minus-sign')
    else
      toggle.data("state", "close")
      toggle.find('span').removeClass('glyphicon-minus-sign').addClass('glyphicon-plus-sign')

  hideOrShowTable: (event) =>
    target = $(@el).find('#user-task-logs-history-toggle')
    table  = $(@el).find('#user-task-logs-history-table')

    if target.data("state") == "open"
      table.hide "blind", 200, @changeToggle
    else
      @collection.getPaginated()
      table.show "blind", 200, @changeToggle


  reloadPerPage: (event) =>
    @collection.getPaginated data: { per_page: event.target.value, page: 1 }


  deleteUserTaskLog: (event) =>
    modal   = $(@el).find('#delete-modal')

    @collection.deleteItem(modal.data("task")).error(@showDeleteError).always(@getCurrentAfterDelete)

  getCurrentAfterDelete: () =>
    Tasktimer.Views.Initialized.UserWorkLogs.IndexView.collection.fetchCurrent({reset: true})
    @collection.getPaginated()

  askPermissionToDelete: (event) =>
    trigger = $(event.target)
    modal   = $(@el).find('#delete-modal')

    modal.data("task", trigger.data("id"))
    modal.modal("show")

  showDeleteError: (error) =>
    if error.status == 403
      @flash_error.displayDangerMessage(error.responseJSON.id)

  render: () =>
    @createOverlay($(@el))

    @setUpModal()
    @buildTable()
    @setUpPagination()
    @setCount()
    @setupMousetrap()

    @removeOverlay($(@el))
