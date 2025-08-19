$(document).on('rails_admin.dom_ready', function(){
  if($('li[data-model="user_work_log"]').hasClass('active')){
    $('[data-toggle="tooltip"]').tooltip();
    $('#new-user-task-log').remoteForm({
      class: 'modal-lg',
      success: function(data, status, xhr) {
        location.reload();
      }
    });
  }
});
