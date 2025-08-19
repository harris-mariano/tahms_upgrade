$(function() {
	setDropdowns();
  $('.best_in_place').best_in_place();
  $('.has-tooltip').tooltip();
})

function setDropdowns() {
	$('#tasklog_filterform select').select2({
    width: '100%'
  });

  $("#category_id").on("change", updateData).change();
}

function updateData(event){
  var trigger   = $(event.target);
  var selected  = $("#category_id").find(":selected");

  $("#action_id optgroup").removeClass("hidden");
  $("#game_id").attr("disabled", false);

  if(trigger.val() != ""){
    $("#action_id optgroup[label!=" + selected.text() + "]").addClass("hidden");

    if($("#action_id :selected").closest('optgroup').attr('label') != selected.text()){
      $("#action_id").val(null);
    }

    if(selected.text() != "WORK"){
      $("#game_id").val(null).attr("disabled", true).change();
    }

    $("#action_id").change();
  }
}

function tasklog_clearfilter() {
	$('#tasklog_startdate').val('');
	$('#tasklog_enddate').val('');
	setDropdowns();
}
