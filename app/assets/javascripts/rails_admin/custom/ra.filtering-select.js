/*
 * Patch for Remote Form
 */
(function($) {
  $.extend($.ra.filteringSelect.prototype, {
    _getResultSet: function(request, data, xhr) {
      var self    = this;
      var matcher = new RegExp($.ui.autocomplete.escapeRegex(request.term), "i");

      return $.map(data, function(el, i) {
        if ((el.id || el.value) && (xhr || matcher.test(el.label))) {
          return {
            label: el.label ? self._escapeLabel(el.label) : el.id,
            value: el.label || el.id,
            id: el.id || el.value
          };
        }
      });
    },
    _escapeLabel: function(string){
      var entityMap = {
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': '&quot;',
        "'": '&#39;',
        "/": '&#x2F;'
      };

      return String(string).replace(/[&<>"'\/]/g, function (s) {
        return entityMap[s];
      });
    }
  });
})(jQuery);