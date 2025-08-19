var onClickFormTrigger = function(){
  var trigger = $(this);
  var downloadTranslation = $('.site_manual_translations').data('download-translation');
  var target  = $("#manual-modal-form");

  $("#manual-form .validation-messages").empty();
  //add breadcrumb
  target.find(".modal-header .action").text("[" + trigger.data("label") + "]");
  //add data
  target.find("#manual_id").val(trigger.data("item").id);
  target.find("#manual_version").val(trigger.data("item").version);
  target.find("#manual_active_flag_" + trigger.data("item").active_flag).prop('checked', true);
  target.find("#manual_en_file").val(null);
  target.find("#manual_ja_file").val(null);
  //add links if available
  target.find('.manual-link').remove();
  if(trigger.data("en-path") != null){
    var area = $("<a>").attr('href', trigger.data("en-path")).addClass("manual-link");

    area.append('<i class="fa fa-download" aria-hidden="true"></i>');
    area.append(' ' + downloadTranslation);
    target.find('#manual_en_file').parent().append(area);
  }

  if(trigger.data("ja-path") != null){
    var area = $("<a>").attr('href', trigger.data("ja-path")).addClass("manual-link");

    area.append('<i class="fa fa-download" aria-hidden="true"></i>');
    area.append(' ' + downloadTranslation);
    target.find('#manual_ja_file').parent().append(area);
  }
}

var onSubmitFormError = function(object){
  if(object.status == CONSTANTS.RESPONSE_CODES.VALIDATION_FAILED || object.status == CONSTANTS.RESPONSE_CODES.ACTIVERECORD_MYSQL){
    var target = $("#manual-form .validation-messages");
    var errors = object.responseJSON;

    target.empty();
    $.each(errors, function(index, error){
      var box = $("<div>").addClass("alert alert-danger").append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button>');

      box.append(error);
      target.append(box);
    });
  } else if(object.status == 413) {
    if($('.site_manual_user_permanent').data('user-permanent')){
      alert($(object.responseText).text() + "\r\nNGINX cannot handle request size!\r\nPlease update nginx.conf");
    }
  } else if(object.status == 401) {
    var target = $("#manual-form .validation-messages");
    var errors = [I18n.t('messages.not_permitted')];

    target.empty();
    $.each(errors, function(index, error){
      var box = $("<div>").addClass("alert alert-danger").append('<button type="button" class="close" data-dismiss="alert" aria-label="Close"><span aria-hidden="true">&times;</span></button>');

      box.append(error);
      target.append(box);
    });
  }
}

var sizeValidationFailed = function(element){
  var text = $(element).data("invalid");
  alert(text);
}

var onSubmitForm = function(e){
  e.preventDefault();

  var form  = $("#manual-form");
  var items = new FormData();

  invalid = null;
  form.find("input").each(function(index, element){
    var element = $(element);

    if(element.attr("type") == "file"){
      if(file = element.get(0).files[0]){
        if(file.size >= CONSTANTS.MANUAL.FILE_SIZE_MAX){
          invalid = element
          return false;
        } else {
          items.append(element.attr('name'), element.get(0).files[0]);
        }
      }
    } else if(element.attr("type") == "radio"){
      if(element.is(":checked")){
        items.append(element.attr('name'), element.val());
      }
    } else {
      items.append(element.attr('name'), element.val());
    }
  });

  if(invalid != null){
    sizeValidationFailed(invalid)
    return false;
  }

  $.ajax({
    type: "POST",
    url: form.attr('action'),
    data: items,
    dataType: "JSON",
    cache: false,
    contentType: false,
    processData: false,
  }).error(onSubmitFormError).success(function(json){
    location.reload();
  });

  return false;
}

$(function(){
  if($('li[data-model="Manuals"]').hasClass('selected')){
    $(".form-trigger").on("click", onClickFormTrigger);
    $("#manual-form").on("submit", onSubmitForm);
  }
});
