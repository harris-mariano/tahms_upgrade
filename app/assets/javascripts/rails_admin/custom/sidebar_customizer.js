$(function(){
  var target    = $(".sidebar-nav")
  var childrens = target.children().map(function(){ return $(this).children().length })
  var total     = 0;

  $.each(childrens,function() {
      total += this;
  });

  if(total == 0){
    target.hide()
    target.next().css({width: "100%", margin: "0px"});
  }
});