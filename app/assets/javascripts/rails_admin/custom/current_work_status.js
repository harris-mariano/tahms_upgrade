var loadList = function(){
  $.ajax({
    type: 'GET',
    url: location.href,
    contentType: "application/json",
    dataType: 'json'
  }).success(reloadTable).error(onErrorReload);
}

var reloadTable = function(data){
  $('#current-work-status-result-table tbody').empty().append(data.html);
  $('.modaled-button').on('click', onClickActionButton);
}

var onErrorReload = function(data) {
  location.reload();
}

var onClickActionButton = function(event){
  var trigger = $(this);
  var modal   = $("#action-modal");
  var url     = location.origin + location.pathname;
  var err_div = modal.find('.validation-errors');

  modal.find('.modal-content-form, .form-content').hide();
  modal.find('.loading-body, .prompt-message').show();
  err_div.empty();

  modal.modal();

  $.ajax({
    type: 'POST',
    url: url,
    data: JSON.stringify({id: trigger.data('id'), purpose: trigger.data("purpose")}),
    contentType: "application/json",
    dataType: 'json'
  }).success(onSuccessWithPurpose).error(onErrorWithPurpose);
}

var onSuccessWithPurpose = function(data) {
  var modal = $("#action-modal");

  modal.find('.modal-content-form').show();
  modal.find('.loading-body').hide();

  switch(data.purpose) {
  case CONSTANTS.ADMIN_FORM_PURPOSE.WORK_END_CHECK:
    endWorkModalPrompt(data.target);
    break;
  case CONSTANTS.ADMIN_FORM_PURPOSE.TASK_END_CHECK:
    endTaskModalPrompt(data.target);
    break;
  default:
    console.log("unknown key");
  }
}

var onErrorWithPurpose = function(data) {
  if(data.status == 401){
    showErrorsAndReload([I18n.t('messages.not_permitted')]);
  } else {
    showErrorsAndReload((data.responseJSON || {}).messages);
  }
}

var onClickYes = function(){
  var modal = $('#action-modal');

  modal.find('.form-content').show();
  modal.find('.prompt-message').hide();
}

var endTaskModalPrompt = function(target){
  var modal = $("#action-modal");
  var opts  = modal.find('.select');
  var date  = modal.find('#task_end');
  var min   = new Date(target.task_start);

  modal.find('.user-task-log').show();
  modal.find('.user-work-log').hide();
  modal.data('purpose', CONSTANTS.ADMIN_FORM_PURPOSE.TASK_END_EXEC)
  modal.data('target', target.id);

  if(target.category.name != CONSTANTS.DEFAULT_PROPERTIES.MAIN_CATEGORY){
    $('.with-main-category-only').hide();
  }

  updateEndTimes(date);

  opts.val(target.action.id);
  opts.select2({data: opts.data('items')[parseInt(target.category.id)]});
  date.data("raDatetimepicker").datepicker.data("datepicker").settings.minDate = min;

  modal.modal();
}

var endWorkModalPrompt = function(target){
  var modal = $("#action-modal");
  var date  = modal.find('#work_end');
  var min   = new Date(target.work_start);

  modal.find('.user-work-log').show();
  modal.find('.user-task-log').hide();

  modal.data('purpose', CONSTANTS.ADMIN_FORM_PURPOSE.WORK_END_EXEC);
  modal.data('target', target.id);

  updateEndTimes(date);

  date.data("raDatetimepicker").datepicker.data("datepicker").settings.minDate = min;

  modal.modal();
}

var updateEndTimes = function(target) {
  $.ajax({
    type: 'GET',
    url: '/public_actions/server_time',
    contentType: "application/json",
    dataType: 'json',
    success: function(time) {
      target.val(time);
      target.data("raDatetimepicker").timepicker.val(moment.parseZone(time).format('HH:mm'))
      target.data("raDatetimepicker").datepicker.val(moment.parseZone(time).format('YYYY-MM-DD'))
    }
  });
}

var submitForm = function(event){
  var modal = $("#action-modal");
  var data  = getInputValues();
  var url   = location.origin + location.pathname;

  modal.find('.modal-content-form').hide();
  modal.find('.loading-body').show();

  $.ajax({
    type: 'POST',
    url: location.href,
    data: data,
    dataType: 'json'
  }).success(onSuccessSubmitForm).error(onErrorSubmitForm);

  return false;
}

var onSuccessSubmitForm = function(data){
  $("#action-modal").modal("hide");
  loadList();
}

var onErrorSubmitForm = function(data){
  if(data.status == 401){
    showErrorsAndReload([I18n.t('messages.not_permitted')]);
  } else {
    var modal = $("#action-modal");

    if(data.status == CONSTANTS.RESPONSE_CODES.VALIDATION_FAILED){
      var error_div = modal.find('.validation-errors');

      error_div.empty();

      $.each(data.responseJSON.errors, function(index, error){
        var content = $('<div>').addClass('alert alert-danger alert-dismissible').text(error);

        content.append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">×</span></button>');
        error_div.append(content);
      });

      modal.find('.modal-content-form').show();
      modal.find('.loading-body').hide();
    } else {
      showErrorsAndReload((data.responseJSON || {}).messages);
    }
  }
}

var showErrorsAndReload = function(errors){
  var modal     = $("#action-modal");
  var error_div = $('#error-stuffs');

  if(errors == null){
    errors = [I18n.t("messages.an_error_happened")];
  }

  $.each(errors, function(index, error){
    var content = $('<div>').addClass('alert alert-danger alert-dismissible').text(error);

    error_div.empty();
    content.append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">×</span></button>');
    error_div.append(content);
  });

  modal.modal("hide");
  loadList();
}

var isInMinimum = function(hour, minute){
  var modal = $("#action-modal");
  var target;

  if(modal.data("purpose") == CONSTANTS.ADMIN_FORM_PURPOSE.WORK_END_EXEC){
    target = modal.find("#work_end");
  } else {
    target = modal.find("#task_end");
  }

  if(minute == null){
    minute = target.data("raDatetimepicker").timepicker.data("timepicker").minutes;
  }

  var date_picker   = target.data("raDatetimepicker").datepicker.data("datepicker");
  var selected_date = new Date(target.data("raDatetimepicker").datepicker.val());
  var minimum_date  = target.data("raDatetimepicker").datepicker.data("datepicker").settings.minDate;

  selected_date.setHours(hour);
  selected_date.setMinutes(minute);

  return selected_date >= minimum_date;
}

var getInputValues = function(){
  var modal = $("#action-modal");
  var items = {};

  items['id'] = modal.data("target");

  switch(modal.data("purpose")) {
  case CONSTANTS.ADMIN_FORM_PURPOSE.WORK_END_EXEC:
    items['purpose']  = CONSTANTS.ADMIN_FORM_PURPOSE.WORK_END_EXEC
    items['work_end'] = modal.find('#work_end').val();
    break;
  case CONSTANTS.ADMIN_FORM_PURPOSE.TASK_END_EXEC:
    items['purpose']    = CONSTANTS.ADMIN_FORM_PURPOSE.TASK_END_EXEC
    items['task_end']   = modal.find('#task_end').val();
    items['action_id']  = modal.find('#action_id').val();
    items['comment']    = modal.find('#comment').val();

    if(modal.find('#count').is(':visible')){
      items['count'] = modal.find('#count').val();
    }
    break;
  default:
    console.log("unknown key");
  }

  return items;
}

$(function(){
  if($('#action-modal-form').length > 0) {
    $("#task_end, #work_end").data("raDatetimepicker").timepicker.data("timepicker").settings.onHourShow = isInMinimum;
    $("#task_end, #work_end").data("raDatetimepicker").timepicker.data("timepicker").settings.onMinuteShow = isInMinimum;
  }

  $('.yes-control').on('click', onClickYes);
  $('.modaled-button').on('click', onClickActionButton);
  $('#action-modal-form').on('submit', submitForm);
});
