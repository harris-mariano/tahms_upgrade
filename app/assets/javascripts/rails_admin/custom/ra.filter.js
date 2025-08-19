
(function($) {
  $.filters.old_append = $.filters.append;

  $.extend($.filters, {
    append: function(field_label, field_name, field_type, field_value, field_operator, field_options, index) {

      if(field_type == 'enum'){
        var value_name = 'f[' +  field_name + '][' + index + '][v]';
        var operator_name = 'f[' +  field_name + '][' + index + '][o]';

        var multiple_values = ((field_value instanceof Array) ? true : false)
        var control = '<select style="display:' + (multiple_values ? 'none' : 'inline-block') + '" ' + (multiple_values ? '' : 'name="' + value_name + '"') + ' data-name="' + value_name + '" class="select-single input-sm form-control">' +
        '<option value="_discard">...</option>' +
        '<option ' + (field_value == "_present" ? 'selected="selected"' : '') + ' value="_present">' + RailsAdmin.I18n.t("is_present") + '</option>' +
        '<option ' + (field_value == "_blank"   ? 'selected="selected"' : '') + ' value="_blank">' + RailsAdmin.I18n.t("is_blank") + '</option>' +
        '<option disabled="disabled">---------</option>' +
        $.filters._escapeScript(field_options) +
        '</select>' +
        '<select multiple="multiple" style="display:' + (multiple_values ? 'inline-block' : 'none') + '" ' + (multiple_values ? 'name="' + value_name + '[]"' : '') + ' data-name="' + value_name + '[]" class="select-multiple input-sm form-control">' +
        $.filters._escapeScript(field_options) +
        '</select> ' +
        '<a href="#" class="switch-select"><i class="icon-' + (multiple_values ? 'minus' : 'plus') + '"></i></a>';

        var content = '<p class="filter form-search">' +
        '<span class="label label-info form-label"><a href="#" class="delete"><i class="icon-trash icon-white"></i></a> ' + field_label + '</span> ' +
        control + " " +
        '</p> ';
        $('#filters_box').append(content);
        $('#filters_box .date').datepicker(this.options.regional.datePicker);
        $("hr.filters_box:hidden").show('slow');
      } else {
        $.filters.old_append(field_label, field_name, field_type, field_value, field_operator, field_options, index);
      }
    },
    _escapeScript: function(string){
      var entityMap = {
        "<script>": "&lt;script&gt;",
        "</script>": "&lt;&#x2F;script&gt;"
      };

      return String(string).replace(/(<\/?script>)/g, function (s) {
        return entityMap[s];
      });
    }
  });
})(jQuery);
