$(function () {
  if($('li[data-model="Settings"]').hasClass('selected')){
    $( "#auto_end_minutes, #auto_end_hours" ).change(function() {
      var max = parseInt($(this).attr('max'));
      var min = parseInt($(this).attr('min'));
      if ($(this).val() > max)
      {
        $(this).val(max);
      }
      else if ($(this).val() < min)
      {
        $(this).val(min);
      }
    });

    $( "#auto_end_minutes, #auto_end_hours" ).keypress(function(e){
      if (e.which != 8 && e.which != 0 && (e.which < 48 || e.which > 57)) {
        return false;
      }
    });
  }
});
