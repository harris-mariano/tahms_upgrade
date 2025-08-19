$(function() {
  $('.best_in_place').bind('ajax:error', function(event, xhr, status){
    alert(JSON.parse(xhr.responseText)["error"]);
  });
});
