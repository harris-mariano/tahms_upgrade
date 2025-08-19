var verifyHideSelect = function(event){
  var value = $(':radio[name="scope"]:checked').val()

  $(".hidable").each(function(index, element){
    if($(element).data("value") == value){
      $(element).removeClass("hidden")
    } else {
      $(element).addClass("hidden")
    }
    if(value == 0)
      $("#user_id").val(null).trigger("change")
    else
      $("#user_team_id").val(null).trigger("change");
    $(element).children().find('span.select2-container').css('width', 232)
  });
}

var branch_changed  = function() {
  var selected_branch_id = '';
  var users_list    = $('.user_today_status_users').data('users');
  
  if(selected_branch_id != $( "#branch_id" ).val() )
    $("#user_id").val(null).trigger("change");

  selected_branch_id = $( "#branch_id" ).val();
  if($(':radio[name="scope"]:checked').val() == 1){
    var users = $.map( users_list, function(n){
        if(n.branch_id == selected_branch_id){
          return n;
        }
      });
      var target = $("#user_id");

      if(selected_branch_id == 0){
        users = $.map( users_list, function(n){ return n });
      }

      target.empty();

      for(var index in users){
        target.append($("<option></option>").attr("value", users[index].id).text(users[index].name));
      }

      target.val(0).change(); 
  }
}

$(function($){
  if( $('.user_today_status_root_link.active').length ){
    var user_ids = $("#user_id").val();

    $(':radio[name="scope"]').change(verifyHideSelect).change();
    $( "#branch_id" ).change(branch_changed);
    $(':radio[name="scope"]').change(branch_changed).change();
    
    $("#user_id").val(user_ids).change();

    if($('input[name=chart_type]:checked').val() == 'pie'){
      $('.chart-list').masonry({
        columnWidth: '.list-group',
        itemSelector: '.list-group'
      });
    }
  }
});
