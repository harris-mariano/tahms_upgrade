(function () {
  if ( typeof window.CustomEvent === "function" ) return false;

  function CustomEvent ( event, params ) {
    params = params || { bubbles: false, cancelable: false, detail: undefined };
    var evt = document.createEvent( 'CustomEvent' );
    evt.initCustomEvent( event, params.bubbles, params.cancelable, params.detail );
    return evt;
   }

  CustomEvent.prototype = window.Event.prototype;
  window.CustomEvent = CustomEvent;
})();

$(document).on("keydown", function (event) {
  if (event.which === 8 && !$(event.target).is("input, textarea")) {
   event.preventDefault();
  } else {
    event.stopPropagation();
  }
});

$(document).ready(function() {
  $( "#admin-dashboard-link" ).off("click").click(function() {
    window.location = $(this).attr('href');
  });

  $('[data-toggle="tooltip"]').tooltip();
  $("[name='settings[locale]']").on('change', currentLocaleChanged)
}); /* end document */

/* functions */

function onErrorDelete(event, xhr, error){
  if(xhr.status == 401){
    var error_json = JSON.parse(xhr.responseText);

    $('#modal-body-error').remove();
    $('#errorModal').find('.modal-header').after($('<div class="modal-header text-danger text-center" id="modal-body-error">').text(error_json.error))
  }
}

function deleteTask(buttonHTML){
  // sets up modal for deleting task logs
  $('#error-message').html(I18n.t('messages.delete_this_task_prompt'));
  $('#button-area').html(buttonHTML);
  $("#button-area form").attr("action", $("#button-area form").attr("action") + location.search);
  $('#errorModal').modal();

  $('#button-area').find('form').on('ajax:error', onErrorDelete);
  $('#errorModal').on('hidden.bs.modal', function () {
    $('#modal-body-error').remove();
  })
}

function replotForHideAxes(plot){
  plot._replot = plot.replot;

  plot.replot = function(){
    var is_all_hidden = plot.legend._series.every(function(series){return series.show != true});

    $.each(plot.axes, function(axes_index, axis){
      $.each(plot.legend._series, function(series_index, series){
        if(axis.label == series.label){
          if(axes_index.charAt(0) == 'y'){
            plot.axes[axes_index].show = series.show;
          } else {
            if(is_all_hidden){
              plot.axes[axes_index].show = false;
            } else {
              plot.axes[axes_index].show = true;
            }
          }
        }
      });

    });

    plot._replot();
  }
}

function currentLocaleChanged(event){
  $(event.target).closest(".setting-section").submit();
}

function duration_string(initial_time_diff){
  if(initial_time_diff == "-"){
    return initial_time_diff;
  } else {
    time_diff = parseInt(initial_time_diff);

    hrs = Math.round(time_diff / 3600)
    time_diff -= Math.max((hrs * 3600), 0)

    mins = Math.round(time_diff / 60)
    time_diff -= Math.max((mins * 60), 0)

    secs = Math.max(time_diff, 0)

    return padNumber(hrs, 2) + ":" + padNumber(mins, 2) + ":" + padNumber(secs, 2);
  }
}

function padNumber(number, size) {
  number = number.toString();

  if(number.length < size){
    while((number.length < size)){
      number = "0" + number
    }
  }

  return number;
}


/* functions */

$.expr[':'].truncated = function(obj) {
  var $this = $(obj);
  var $c = $this
             .clone()
             .css({display: 'inline', width: 'auto', visibility: 'hidden'})
             .appendTo('body');

  var c_width = $c.width();
  $c.remove();

  if ( c_width > $this.width() )
    return true;
  else
    return false;
};
