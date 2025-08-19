$(function(){
  if($("#customer-cost-chart-area").length > 0){
    $('html,body').animate({
      scrollTop: $("#customer-cost-chart-area").offset().top - 200
    }, 500);
  }
});