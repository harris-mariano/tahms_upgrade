var notificationOnClose = function(){
  window.system_notification_count = window.system_notification_count > 0 ? window.system_notification_count - 1 : 0;
}

var notificationOnShow = function(){
  if(window.system_notification_count <= CONSTANTS.SYSTEM_NOTIFICATION_LIMIT){
    window.system_notification_count += 1;
  }
}

var retrieveUnreadNotifications = function(data){
  var badge = $('#system-notification-menu span.badge');

  if(data.length > 0){
    badge.removeClass('hidden').text(data.length);

    if(window.system_notification_count <= CONSTANTS.SYSTEM_NOTIFICATION_LIMIT){
      var notification = new Notification(I18n.t('activerecord.models.system_notification', {count: 2}), {
        body: I18n.t('labels.unread_count', {count: data.length}),
        icon: CONSTANTS.NOTIFICATION
      });

      notification.addEventListener('show', notificationOnShow);
      notification.addEventListener('close', notificationOnClose);
    }
  } else {
    badge.addClass('hidden').text('');
  }
}

var startTimeout = function(data, xhr, status){
  if((data == null) || (data && data.status != 401)){
    setTimeout(initiateRetrieval, 30 * 60 * 1000);
  }
}

var initiateRetrieval = function(){
  $.getJSON(RAILS_PATHS.SYSTEM_NOTIFICATIONS_PATH).done(retrieveUnreadNotifications).always(startTimeout);
}

$(function(){
  window.system_notification_count = 0;

  startTimeout();
});