/*
 * Patch for Remote Form
 */
(function($) {
  $.extend($.ra.remoteForm.prototype, {

    _bindModalOpening: function(e, url) {
      e.preventDefault();
      widget = this;
      if($("#modal").length)
        return false;

      var dialog = this._getModal();

      setTimeout(function(){ // NOTE: this one has timeout due to animations
        $.ajax({
          url: url,
          beforeSend: function(xhr) {
            xhr.setRequestHeader("Accept", "text/javascript");
          },
          success: function(data, status, xhr) {
              dialog.find('.modal-body').html(data);
              widget._bindFormEvents();
          },
          error: function(xhr, status, error) {
            dialog.find('.modal-header-title').text(I18n.t('admin.messages.an_error_occured'));
            dialog.find('.modal-footer').remove();

            try{
              var data = JSON.parse(xhr.responseText);

              if(data.error){
                dialog.find('.modal-body').html(data.error);
              } else {
                dialog.find('.modal-body').html(xhr.responseText);
              }
            }catch(e){
              dialog.find('.modal-body').html(xhr.responseText);
            }
          },
          dataType: 'text'
        });
      },200);

    },

    _bindFormEvents: function() {
      var widget = this,
          dialog = this._getModal(),
          form = dialog.find("form"),
          saveButtonText = dialog.find(":submit[name=_save]").html(),
          cancelButtonText = dialog.find(":submit[name=_continue]").html();
      dialog.find('.form-actions').remove();

      form.attr("data-remote", true);
      dialog.find('.modal-header-title').text(form.data('title'));
      dialog.find('.cancel-action').unbind().click(function(){
        dialog.modal('hide');
        return false;
      }).html(cancelButtonText);

      dialog.find('.save-action').unbind().click(function(){
        form.submit();
        return false;
      }).html(saveButtonText);

      $(document).trigger('rails_admin.dom_ready', [form])

      if(form.data('complete-binded') != true){
        form.bind("ajax:complete", function(xhr, data, status) {
          form.data('complete-binded', true);
          if (status == 'error') {
            try{
              var parsed_data = JSON.parse(data.responseText);

              if(parsed_data.error){
                // var error_alert = $(
//                   '<div class="alert alert-danger alert-dismissible fade in" role="alert">\
//                     <button type="button" class="close" data-dismiss="alert" aria-label="Close">\
//                       <span aria-hidden="true">×</span>\
//                     </button>\
//                     <p>' + parsed_data.error + ' </p>\
//                   </div>'
//                 );
//                 dialog.find('.modal-body').prepend(error_alert);
                dialog.find('.modal-body').html(parsed_data.error);
              } else {
                dialog.find('.modal-body').html(data.responseText);
              }
            }catch(e){
              dialog.find('.modal-body').html(data.responseText);
            }

            if(data == null || (data != null && (data.status == null || data.status != 406))){
              dialog.find('.modal-footer').remove();
            }
            widget._bindFormEvents();
          } else {
            var json = $.parseJSON(data.responseText);
            var option = '<option value="' + json.id + '" selected>' + json.label + '</option>';
            var select = widget.element.find('select').filter(":hidden");

            if(widget.element.find('.filtering-select').length) { // select input
              var input = widget.element.find('.filtering-select').children('.ra-filtering-select-input');
              input.val(json.label);
              if (!select.find('option[value=' + json.id + ']').length) { // not a replace
                select.html(option).val(json.id);
                widget.element.find('.update').removeClass('disabled');
              }
            } else { // multi-select input
              var input = widget.element.find('.ra-filtering-select-input');
              var multiselect = widget.element.find('.ra-multiselect');
              if (multiselect.find('option[value=' + json.id + ']').length) { // replace
                select.find('option[value=' + json.id + ']').text(json.label);
                multiselect.find('option[value= ' + json.id + ']').text(json.label);
              } else { // add
                select.prepend(option);
                multiselect.find('select.ra-multiselect-selection').append(option);
              }
            }
            widget._trigger("success");
            dialog.modal("hide");
          }
        });
      }

    },

    _getModal: function() {
      var widget = this;
      if (!widget.dialog) {
        widget.dialog = $('<div id="modal" class="modal fade">\
            <div class="modal-dialog ' + widget.options.class + '">\
            <div class="modal-content">\
            <div class="modal-header">\
              <a href="#" class="close" data-dismiss="modal">&times;</a>\
              <h3 class="modal-header-title">...</h3>\
            </div>\
            <div class="modal-body">\
              ...\
            </div>\
            <div class="modal-footer">\
              <a href="#" class="btn cancel-action">...</a>\
              <a href="#" class="btn btn-primary save-action">...</a>\
            </div>\
            </div>\
            </div>\
          </div>')
          .modal({
            keyboard: true,
            backdrop: true,
            show: true
          })
          .on('hidden.bs.modal', function(){
            widget.dialog.remove();   // We don't want to reuse closed modals
            widget.dialog = null;
          });
        }
      return this.dialog;
    }
  });
})(jQuery);
