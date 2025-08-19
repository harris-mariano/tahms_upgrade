$(document).on('rails_admin.dom_ready', function(){
  if($('.human_cost_matrix_collection_link.active').length){
    $(".cost-container-input").hide();

    if($('.human_cost_matrix_permission').data('permission')){
      $(".cost-container-span").dblclick(function(){
        $(this).hide();
        $(this).parent().find(".cost-container-input").show().focus();
        $(this).parent().find(".cost-container-input").val($(this).text());
      });
    }

    $(".cost-container-input").keyup(function(e) {
      if (e.keyCode == 27) { // escape key maps to keycode `27`
        $(this).hide();
        $(this).closest(".cost-matrix-form").find(".cost-container-span").show();
      }
    });

    $('.month').bootstrap_datepicker({
        format: "mm/yyyy",
        minViewMode: 1,
        autoclose: true,
        todayHighlight: true,
        language: I18n.locale
    });

    $('.fill-and-scroll-child').jScrollPane({showArrows: true});
    $('.prevent-input').keydown(function(){
      return false;
    });

    $('.cost-matrix-form').on('ajax:error', function(xhr, error, status){
      if(error.status == 401){
        obj = JSON.parse(error.responseText);

        if(obj.error != null){
          alert(obj.error);
        }
      }
    });
  }
});
