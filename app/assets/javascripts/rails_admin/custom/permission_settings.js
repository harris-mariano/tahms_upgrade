var onSuccessEditForm = function(xhr, object, error){
  if(object.status != 406){
    try{
      var data = JSON.parse(object.responseText);

      if(data.label && data.id){
        $('.edit-user-group a[data-id=' + data.id + ']').closest('td').children('.user-group-name').text(data.label);
      }

      reloadTable();
    }catch(e){
      console.log('cannot parse!');
    }
  }
}

var reloadTable = function(){
  $.get(location.pathname + ".js" + location.search).success(reloadTableSuccess).error(reloadTableError);
}

var reloadTableSuccess = function(data, status, xhr){
  eval(data);
}

var reloadTableError = function(data, status, xhr){
  location.reload();
}

var onCompleteDeleteUserGroup = function(xhr, object, error){
  var alert_div = $(object.responseText).find('.content > .alert').get(0);

  if(alert_div){
    alert_div.removeChild(alert_div.children[0]);

    alert(alert_div.textContent);
  }

  location.reload();
}

var removeLockAjax = function(e){
  var edit_form       = $(e.target).find('form#edit_user_group').get(0);
  var remove_lock_url = edit_form.action.replace(new RegExp('/edit' + '$'), '/remove_lock');

  $.ajax({
    type: "POST",
    url: remove_lock_url,
    dataType: "json"
  }).success(function(){
    window.onbeforeunload = null;
  });

  return true;
}

var bindFormUjs = function(form){
  if($(form).data('bound') != true){
    $(form).data('bound', true);

    $(form).bind("ajax:complete", onSuccessEditForm);
    $($(form).closest('.modal')).on('hidden.bs.modal', removeLockAjax);

    window.onbeforeunload = removeLockAjax;
  }
}

var beforeDeleteUserGroup = function(){
  $(this).find('button.delete i.fa').removeClass('fa-times').addClass('fa-cog fa-spin fa-fw');
}

var onToggle = function (e) {
  var target = $('[aria-controls=' + e.target.id + ']').find("i");

  if(e.type == "shown"){
    target.addClass('fa-minus').removeClass('fa-plus');
  } else {
    target.addClass('fa-plus').removeClass('fa-minus');
  }
}

/**
* MUTATION OBSERVER -- START
**/
var MutationObserver = window.MutationObserver || window.WebKitMutationObserver || window.MozMutationObserver;

if(MutationObserver){
  var observer = new MutationObserver(function (mutations, me) {
    var edit_form = document.querySelector('form#edit_user_group');

    if(edit_form){
      bindFormUjs(edit_form);
    }
  });
}
/**
* MUTATION OBSERVER -- END
**/

var initialize = function(){
  $("#data-table-admin").tableHeadFixer({'left': 1, head: true, right: $('#data-table-admin th.table-actions').length});
  $('.scrollbar-rail').scrollbar({ "showArrows": true, "scrollx": "advanced", "scrolly": "advanced" });

  $('.delete-user-group form').on('ajax:complete', onCompleteDeleteUserGroup);
  $('.delete-user-group form').on('ajax:beforeSend', beforeDeleteUserGroup);

  $('[data-toggle="tooltip"]').tooltip({container: 'body'});
  $('[data-tooltip="true"]').tooltip();


  if(MutationObserver){
    observer.observe(document.body, { childList: true, subtree: true });

    $('.edit-user-group').remoteForm({class: 'modal-lg'});
  } else {
    // Fallback is to reload page

    $('.edit-user-group').remoteForm({
      class: 'modal-lg',
      success: function(data, status, xhr) {
        location.reload();
      }
    });
  }

  $('#user-group-permission-mapping .collapse').collapse({toggle: false}).on('hidden.bs.collapse', onToggle).on('shown.bs.collapse', onToggle);
}

$(function(){
  if($('.permission_settings_root_link').hasClass('selected')){
    $('.nav-tabs a').click(function (e) {
      e.preventDefault();
      $(this).tab('show');
    });
    $('#user-group-tab').addClass('active');

    initialize();
  }
});


$(document).on('rails_admin.dom_ready', function() {
  $('#new-user-group').remoteForm({
    class: 'modal-lg',
    success: function(data, status, xhr) {
      location.reload();
    }
  });
});
