$(function(){
  //Sort table rows
  if( $('.game_statistics_root_link.active').length ){
    $(".table").each( function(i){
      $(this).tablesorter();
    });

    //Drag+Drop
    $("ol.company-list").sortable({
      handle: '.company-name',
      onDrop: function  ($item, container, _super) {
        var $clonedItem = $('<li/>').css({height: 0});
        $item.before($clonedItem);
        $clonedItem.animate({'height': $item.height()});

        $item.animate($clonedItem.position(), function  () {
          $clonedItem.detach();
          _super($item, container);
        });
      },
      onDragStart: function ($item, container, _super) {
        var offset = $item.offset(),
            pointer = container.rootGroup.pointer;

        adjustment = {
          left: pointer.left - offset.left,
          top: pointer.top - offset.top
        };
        _super($item, container);
      },
      onDrag: function ($item, position) {
        $item.css({
          left: position.left - adjustment.left,
          top: position.top - adjustment.top
        });
      }
    });

    // Show/Hide
    $('.company-name').next().hide();
    $('#show-all').click(function(event){
      $( ".table-container" ).each( function(index){
        $(this).slideDown("fast", function(){
          $(this).prev().find('.arrow-button').text(function(i, text){
            return $(this).data("open")
          });
        });
      });
    });
    $('#collapse-all').click(function(event){
      $( ".table-container" ).each( function(index){
        $(this).slideUp("fast", function(){
          $(this).prev().find('.arrow-button').text(function(i, text){
            return $(this).data("close")
          });
        });
      });
    });
    $( ".slide-toggle-btn, .arrow-button" ).click(function(event) {
      event.preventDefault();
      $(this).parent().next(".table-container").slideToggle("fast", function(){
        $(this).prev().find('.arrow-button').text(function(i, text){
          if($(this).data("close") == text)
            return $(this).data("open")
          else
            return $(this).data("close")
        });
      });
    });
  }
})