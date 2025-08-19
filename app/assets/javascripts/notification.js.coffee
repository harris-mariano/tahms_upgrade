checkNotificationPermission = () =>
  if window.Notification?
    message = $('<p>').text(I18n.t("messages.notifications_#{Notification.permission}"))

    if $('#notification-settings').length > 0
      showSettingsNotificationStatus(message)
    else if Notification.permission != "granted" && $('#flash').length > 0
      showFlashNotificationStatus(message)


showFlashNotificationStatus = (message) =>
  link_box  = $('<div>').append($('<a>').attr('href', RAILS_PATHS.PROFILE_SETTINGS_PATH).text(I18n.t('actions.go_to_settings')))
  container = $('<div>').addClass("alert alert-warning alert-dismissible")

  container.append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button>')
  container.append(message)
  container.append(link_box)

  $('#flash').append(container)


showSettingsNotificationStatus = (message) =>
  target = $('#notification-settings .form-notificatons')
  
  target.empty()
  target.append(message)

  if Notification.permission == "default"
    button = $('<button>').addClass("btn btn-default").text(I18n.t('actions.enable_notifications'))

    button.on 'click', askNotificationPermission
    target.append(button)


askNotificationPermission = () =>
  Notification.requestPermission (status) =>
    checkNotificationPermission()

$ ->
  checkNotificationPermission() if $("#pure-content").data("logged-out") == false
      