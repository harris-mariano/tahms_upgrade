Tasktimer.Views.FlashErrors ||= {}

# TODO: Change this to notification center
class Tasktimer.Views.FlashErrors.ShowView extends Backbone.View
  el: '#flash'

  showPushNotification: (title, error) =>
    if window.notification_count <= window.notification_limit
      window.notification_count = 1 if window.notification_count < 1
      notification = new Notification "#{title} [#{window.notification_count}/6]",
        body: error
        icon: CONSTANTS.NOTIFICATION
      .addEventListener 'close', (event) ->
      	window.notification_count -= 1

  displayDangerMessage: (message) =>
    container = $('<div>').addClass("alert alert-danger alert-dismissible")

    container.append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button>')
    container.append(message)
    @appendDisplayAlert(container)

  displayErrors: (errors) =>
    container = $('<div>').addClass("alert alert-warning alert-dismissible").prop("role", "alert")

    container.html('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button>')

    @appendErrors(container, errors)
    @appendDisplayAlert(container)

  appendErrors: (container, errors) =>
    if Object.keys(errors).length > 0
      $.each Object.keys(errors), (index, item) =>
        $.each errors[item], (i, value) =>
          key = if item == "id" then '' else I18n.t("activerecord.common_attributes.#{item}")
          container.append($('<p>').html("<strong>#{key}</strong> #{value}"))


  appendDisplayAlert: (container) =>
    container.hide()
    $(@el).empty()
    $(@el).html(container)

    container.show 200


  clear: () =>


  render: () =>
    $(@el).html("")
