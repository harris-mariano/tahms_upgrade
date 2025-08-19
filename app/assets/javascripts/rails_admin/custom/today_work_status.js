$(function(){

  //Choosing graph subjects (team/user)
  showChosenScope($('#scope').val());

  $('#scope').on('change', function (e) {
    var valueSelected = this.value;
    showChosenScope(valueSelected);
  });


  // Scroll to Graph Area
  var scrollTopValue
  if ($("hr#first-chart").length != 0) {
    scrollTopValue = $(".search-target-indicator").offset().top - 65
  } else {
    scrollTopValue = 0
  }
  $('html, body').animate({
    scrollTop: scrollTopValue
  }, 750);
});

function showChosenScope(value){
  if (value == 1) {
    $('#choose-team').hide();
    $('#choose-user').show();
  } else {
    $('#choose-team').show();
    $('#choose-user').hide();
  }
}
