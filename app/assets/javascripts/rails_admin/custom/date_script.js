$.filters.options.regional = {
  datePicker: {
    dateFormat: $('.date_format_parameters').data('dateFormat'),
    dayNames: $('.date_format_parameters').data('dayNames'),
    dayNamesShort: $('.date_format_parameters').data('dayNamesShort'),
    dayNamesMin: $('.date_format_parameters').data('dayNamesMin'),
    firstDay: $('.date_format_parameters').data('firstDay'),
    monthNames: $('.date_format_parameters').data('monthNames'),
    monthNamesShort: $('.date_format_parameters').data('monthNamesShort')
  }
}

function ensure_valid_to_value(){
  var start = new Date($('#from').val());

  if(start != "Invalid Date"){
    $("#to").datepicker("option", "minDate", start);
  }
}

function validate_to_date(event){
  var start   = new Date($('#from').val());
  var to      = new Date($('#to').val());
  var target  = $('#to');

  if(start > to){
    event.preventDefault();
    event.stopPropagation();
    target.animate({backgroundColor:'red'}, 300);
    setTimeout(function(){
      target.animate({backgroundColor:'transparent'}, 1000);
    },1000);
    $("#to-date-validation").remove();
    $("<span id ='to-date-validation'>Invalid To Date Value!</span>").insertAfter(target.parent());
    return false;
  }
}

jQuery(function($) {
  $('.date').datepicker($.filters.options.regional.datePicker);
  $('#from').change(ensure_valid_to_value);
  $("#to").closest('form').submit(validate_to_date);
});
