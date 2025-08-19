var today = new Date();
var first_of_month = new Date(today.getFullYear(), today.getMonth(), 1);
var first_of_week = moment().day(1);

var clearMinMaxDates = function() {
  $("form.filter #from").data("DateTimePicker").maxDate(false)
  $("form.filter #to").data("DateTimePicker").minDate(false)
}

var setup_dates = function() {
  $('form#work-status-filter #to').trigger("dp.change");
  $('form#work-status-filter #from').trigger("dp.change");
}

$(function(){

  $('#click-today').click(function(){
    clearMinMaxDates();
    $("#to").data("DateTimePicker").date(moment(today).format('MM/DD/YYYY'));
    $("#from").data("DateTimePicker").date(moment(today).format('MM/DD/YYYY'));
  });

  $('#click-this-week').click(function(){
    clearMinMaxDates();
    $("form.filter #to").data("DateTimePicker").date(moment(today).format('MM/DD/YYYY'));
    $("form.filter #from").data("DateTimePicker").date(moment(first_of_week).format('MM/DD/YYYY'));
  });

  $('#click-this-month').click(function(){
    clearMinMaxDates();
    $("form.filter #to").data("DateTimePicker").date(moment(today).format('MM/DD/YYYY'));
    $("form.filter #from").data("DateTimePicker").date(moment(first_of_month).format('MM/DD/YYYY'));
  });

  $('#click-last-month').click(function(){
    var first_of_last_month = new Date(today.getFullYear(), today.getMonth() - 1, 1);
    var last_of_last_month = new Date(today.getFullYear(), today.getMonth(), 0);

    clearMinMaxDates();
    $("form.filter #from").data("DateTimePicker").date(moment(first_of_last_month).format('MM/DD/YYYY'));
    $("form.filter #to").data("DateTimePicker").date(moment(last_of_last_month).format('MM/DD/YYYY'));
  });
  
  setup_dates();
});
