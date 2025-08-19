$(document).on("ready ajaxComplete", function() {
  date = new Date();
  first_of_month = new Date(date.getFullYear(), date.getMonth(), 1);
  today = new Date();

  // This is needed because user_task_log and user_work_log wont show date
  // filters in the field by default, but the custom admin actions do

  if (window.location.href.indexOf('user_task_log') > -1 || window.location.href.indexOf('user_work_log') > -1){
    if (!$("#to").val()) {
      $("#to").val(moment(today).format('MM/DD/YYYY'));
    }
    if (!$("#from").val()) {
      $("#from").val(moment(first_of_month).format('MM/DD/YYYY'));
    }
  }
})
