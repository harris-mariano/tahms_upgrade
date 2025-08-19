// SECTION: SETUP TOOLBARS
var select_all = function(){
  var select  = $(this).closest(".select-two-with-controls").find("select");
  var options = select.find("option[value!='']");
  var values  = $.map(options, function(a){
    return a.value;
  });

  select.val(values).trigger("change");
  return true;
}

var select_none = function(){
  var select  = $(this).closest(".select-two-with-controls").find("select");

  select.val(null).trigger("change");
  return true;
}

var modifyTriggered = function(){
  var target = $("#" + $(this).data("triggered"));

  if(target.length) {
    var items = target.data("values")[parseInt($(this).val())] || [];

    target.children().remove();
    target.val(null);

    $.each(items, function(index, item){
      var option = $("<option>").val(item[1]).text(item[0]);

      target.append(option);
    });

    target.change();
  }
}

var clearTarget = function(){
  if($.inArray( parseInt($(this).val()), $(this).data("clear-unless")) < 0){
    $("#" + $(this).data("clear-target")).val(null).change();
  }
}

var disableTarget = function(){
  // $("#" + $(this).data("disable-target")).attr('disabled', $.inArray( parseInt($(this).val()), $(this).data("disable-unless")) < 0).change();

  if (!($.inArray( parseInt($(this).val()), $(this).data("disable-unless")) < 0)){
    $("#" + $(this).data("disable-target") + "_field").show()
    $("#" + $(this).data("disable-target") + "_field span.select2-container").css("width", "100%")
  } else {
    $("#" + $(this).data("disable-target")).data("selected", "").change();
    $("#" + $(this).data("disable-target") + "_field").hide()
  }
}

var maxifyTarget = function(){
  if (!($.inArray( parseInt($(this).val()), $(this).data("max-unless")) < 0)){
    $("#" + $(this).data("max-target")).removeAttr('max');
  } else {
    $("#" + $(this).data("max-target")).attr('max', $(this).data("max-value"));
  }
}

var valueTarget = function(){
  if (($.inArray( parseInt($(this).val()), $(this).data("valued-unless")) < 0)){
    $("#" + $(this).data("valued-target")).val($(this).data("valued-value")).closest('.form-group').hide();
  } else {
    $("#" + $(this).data("valued-target")).closest('.form-group').show();
  }
}

$(document).on("ready ajaxComplete load", function() {
  // SECTION: SETUP SELECT2
  $( ".select-two-item" ).each(function(){
    var options = {};

    if($(this).data("blank-option") != true){
      if(default_option = $(this).find("option[value='']").first()){
        options.placeholder = default_option.text().trim();
      }

      if(options.placeholder == null || (options.placeholder != null && options.placeholder.trim() == "")){
        options.placeholder = $(this).data("placeholder") ? $(this).data("placeholder") : "Select Item";
      }
    }

    if($(this).data("allow-clear") == true){
      options.allowClear = true
    }

    $(this).select2(options);

    // callbacks

    var targets = {trigger_target: null, clear_target: null, disable_target: null}

    if($(this).hasClass("select-trigger")){
      targets['trigger_target'] = $("#" + $(this).data("triggered"));
      targets['trigger_target'].data('selected', targets['trigger_target'].val());

      $(this).change(modifyTriggered);
    }

    if($(this).hasClass("select-clear")){
      targets['clear_target'] = $("#" + $(this).data("clear-target"));
      targets['clear_target'].data('selected', targets['clear_target'].val());

      $(this).change(clearTarget);
    }

    if($(this).hasClass("select-disable")){
      targets['disable_target'] = $("#" + $(this).data("disable-target"));
      targets['disable_target'].data('selected', targets['disable_target'].val());

      $(this).change(disableTarget);
    }

    if($(this).hasClass("select-maxified")){
      $(this).change(maxifyTarget);
    }

    if($(this).hasClass("select-value-hide")){
      $(this).change(valueTarget);
    }

    // TODO: Please recheck for multiple selects
    $(this).change();

    $.each(Object.keys(targets), function(index, key){
      if(item = targets[key]){
        if(item.data("selected-item")){
          item.val(item.data("selected-item")).change();
        } else {
          item.val(item.data("selected")).change();
        }
      }
    });
  });

  $(".select-two-with-controls .select-two-button").each(function(){
    switch($(this).data("function")) {
      case "all":
        $(this).click(select_all);
        break;
      case "none":
        $(this).click(select_none);
        break;
      default:
        console.log($(this).data("function") + " function is not yet implemented as select2 toolbar")
    }
  });

  // SECTION SETUP COUNTER
  $(".select-two-with-controls select[multiple]").each(function(){
    $(this).change(function(){
      var values_count = $(this).val() == null ? 0 : $(this).val().length;
      var counter_box  = $(this).parent().find(".counter-box");

      if(counter_box.length == 0){
        counter_box = $("<small class='counter-box text-muted'></small>").prependTo($(this).parent().find(".select-two-controls"));
      }

      counter_box.text(values_count == 0 ? I18n.t('messages.nothing_selected') : I18n.t('messages.count_items_selected', {count: values_count}));
    });
  });
  $("#user_id").val($("#user_id").data('selected-item')).change();
});
