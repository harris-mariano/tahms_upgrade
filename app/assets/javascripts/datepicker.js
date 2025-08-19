$(function() {
	initDatePickers();
});

$(window).bind('page:change', function() {
	initDatePickers();
});

function initDatePickers() {
  $('#tasklog_startdate').datetimepicker({
    defaultDate: false
  });
  $('#tasklog_enddate').datetimepicker({
    defaultDate: false,
  });
	$('#tasklog_startdate').on("dp.change", function (e) {
		$('#tasklog_enddate').data("DateTimePicker").minDate(e.date);
	});
	$('#tasklog_enddate').on("dp.change", function (e) {
		$('#tasklog_startdate').data("DateTimePicker").maxDate(e.date);
	});

	$('form.filter #from').datetimepicker({
		format: 'MM/DD/YYYY',
    locale: I18n.locale
	});
	$('form.filter #to').datetimepicker({
		format: 'MM/DD/YYYY',
		useCurrent: false,
    locale: I18n.locale
	});
	$('form.filter #from').on("dp.change", function (e) {
    if(target_date = e.date == null ? moment($('form.filter #from').val(), "MM/DD/YYYY") : e.date){
      $('form.filter #to').data("DateTimePicker").minDate(target_date);
    }
	});

	$('form.filter #to').on("dp.change", function (e) {
    if(target_date = e.date == null ? moment($('form.filter #to').val(), "MM/DD/YYYY") : e.date){
      $('form.filter #from').data("DateTimePicker").maxDate(target_date);
      if($('form.filter #from').val() == null || $('form.filter #from').val() == ""){
        $('form.filter #from').data("DateTimePicker").date(target_date);
        $('form.filter #to').data("DateTimePicker").minDate(target_date);
      }
    }
	});
  $('form.filter #from, form.filter #to').trigger('dp.change')

	$('.date-selection-no-edit').keydown(function(){ return false; });

};
