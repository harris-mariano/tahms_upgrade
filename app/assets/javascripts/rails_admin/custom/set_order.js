$.when(
  $.getScript("/assets/jquery-sortable.js")
).done(function(){
  if($('.set_order_request').data('model-editable') && $('.set_order_collection_link.active').length){
    var analyzeDropError = function(error){
      console.log(error)
      if(error.status == 401){
        obj = JSON.parse(error.responseText);

        if(obj.error != null){
          alert(obj.error);
        }
      }
    }

    var group = $('.order-list').sortable({
      onDrop: function  ($item, container, _super) {
        var $clonedItem = $('<li/>').css({height: 0});
        $item.before($clonedItem);
        $clonedItem.animate({'height': $item.height()});

        $item.animate($clonedItem.position(), function  () {
          $clonedItem.detach();
          _super($item, container);
        });
        arrangement = group.sortable("serialize").get();
        // console.log( arrangement );

        $.ajax({
          type: "POST",
          url: $('.set_order_request').data('url'),
          data: { target: $('#target_model').val(), arrangement: arrangement, branch_id: $('.set_order_request').data('branch-id'), user_team_id: $('.set_order_request').data('team-id') }
        }).error(analyzeDropError);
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
      },
      serialize: function (parent, children, isContainer) {
        return isContainer ? children.join() : parent.data('object-id');
      }
    });

    $(window).mousemove(function (e) {
      if ($('.dragged') && $('.dragged').length > 0 && !$('html, body').is(':animated')) {
        var bottom = $(window).height() - 50,
          top = 50;
        if (e.clientY > bottom && ($(window).scrollTop() + $(window).height() < $(document).height() - 100)) {
          $('html, body').animate({
            scrollTop: $(window).scrollTop() + 300
          }, 400);
        }
        else if (e.clientY < top && $(window).scrollTop() > 0) {
          $('html, body').animate({
            scrollTop: $(window).scrollTop() - 300
          }, 400);
        } else {
          $('html, body').finish();
        }
      }
    });
  }
});
