var team_changed  = function() {
  var branch_id = $('#branch_id').val().toString();
  var team_id   = $('#team_id').val().toString() == "0" ? "" : $('#team_id').val().toString();
  var target    = $("#user_id");
  var user_list = target.data('user-data');


  target.empty();

  for(var index in user_list){
    var item = user_list[index];

    if((branch_id ? item[3].toString() == branch_id : true) && (team_id ? item[2].toString() == team_id : true)){
      target.append($("<option></option>").attr("value", item[0]).text(item[1]));
    }
  }

  target.val(null).change();
}

$(function($) {
  if( $('.accomplishment_statistics_root_link.active').length || $('.game_statistics_root_link.active').length){
    var user_ids = $("#user_id").val();

    $( "#team_id" ).change(team_changed);
    $( "#branch_id" ).change(team_changed);

    team_changed();
    $("#user_id").val(user_ids).change();
    $("#user_id").val($("#user_id").data('selected-item')).change();
  }
});