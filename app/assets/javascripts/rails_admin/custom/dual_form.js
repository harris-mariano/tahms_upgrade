$(function(){
  setUpDualForms();
});

function setUpDualForms(){
  $(".dual-filter-export-form").each(function(){
    var target_form = $(this);
    var submit_itms = target_form.find(":submit, .dual-form-submit");

    submit_itms.each(function(){
      var submit_button = $(this);

      switch(submit_button.data("method")) {
      case 'URL':
        submit_button.on('click', onClickURLButton);
        break;
      case 'METHOD':
        submit_button.on('click', onClickMethodButton);
        break;
      default:
        console.log("unknown method!")
      }
    });
  });
}

function onClickURLButton(event){
  var trigger = $(event.target);
  var form    = trigger.closest("form");

  form.attr("action", trigger.data("url"));

  if(trigger.attr("type") != "submit"){
    form.submit();
    event.preventDefault();

    return false;
  }
}

function onClickMethodButton(event){
  var trigger = $(event.target);

  return window[trigger.data("method-name")](event.target, trigger.data("method-params"));
}

function exportPlotImage(trigger, chart_id){
  if($('#' + chart_id).length > 0){
    var hyperlink    = trigger;
    var image_data   = $('#' + chart_id).jqplotToImageStr({});

    hyperlink.href = image_data;
    hyperlink.target = '_blank';
    hyperlink.download = location.pathname.split('/').slice(-1)[0] + "_" + (new Date()).getTime();
  } else {
    event.preventDefault();
    alert("No Chart Found!");
    return false;
  }
}
