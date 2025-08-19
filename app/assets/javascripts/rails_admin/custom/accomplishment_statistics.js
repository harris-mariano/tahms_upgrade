var duration_string = function(s){
  var h = Math.floor(s/3600); //Get whole hours
  s -= h*3600;
  var m = Math.floor(s/60); //Get remaining minutes
  s -= m*60;
  return (h < 10 ? '0' + h : h) + ":" + (m < 10 ? '0' + m : m) + ":" + (s < 10 ? '0' + s : s);
}
var actin_checkbox_changed = function(){
  var form = $("#accomplishment-statistics-filter");
  if(form.data('calling') == null){
    form.data('calling', true);
    $.get( form.find('.form-submit').data('url'), $( "#accomplishment-statistics-filter" ).serialize() ).done(success_checkbox_changed);
  }
}
var success_checkbox_changed = function(data){
  var result = $(data).filter("#accomplishment-statistics-containment-div");
  if(!result){
    result = $(data).find("#accomplishment-statistics-containment-div");
  }
  $("#accomplishment-statistics-containment-div").html(result);
  rebind_everything();
}
var work_trs_change = function(){
  var checkbox = $(this).find(".action_ids_selection")[0];
  if($(checkbox).is(':checked')){
    $(checkbox).removeAttr('checked').triggerHandler('change');;
  } else {
    $(checkbox).prop('checked', true).triggerHandler('change');;
  }
}
var bind_trs = function(){
  $(".work_trs").on("click", work_trs_change).find(".action_ids_selection").on('click', function (e) {
    e.stopPropagation();
  });
}
var rebind_everything = function(){
  setUpDualForms();
  $( "#team_id" ).change(team_changed);
  $('.date').datepicker($.filters.options.regional.datePicker);
  $('#from').change(ensure_valid_to_value);
  $("#to").closest('form').submit(validate_to_date);
  $(".action_ids_selection").change(actin_checkbox_changed);
  bind_trs();
}

$(document).on('ready page:load', function(){
  if ($('#accomplishment-statistics-filter').length){
    $(".action_ids_selection").change(actin_checkbox_changed);
    bind_trs();

    var tooltips = $( "[title]" ).tooltip({
      position: {
        my: "left top",
        at: "right+5 top-5"
      }
    });
  }
});
