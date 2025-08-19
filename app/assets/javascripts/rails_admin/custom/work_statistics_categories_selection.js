jQuery(function($) {
  if( $('.work_statistics_categories').length ){
    categories_list = $('.work_statistics_categories').data('category-list');

    $( "#category_id" ).change(function() {
      var sub_categories = categories_list[this.value];
      var target = $("#action_id");

      if(this.value == 0){
        sub_categories = $.map( categories_list, function(n){ return n });
      }

      target.empty();

      for(var index in sub_categories){
        target.append($("<option></option>").attr("value", sub_categories[index][1]).text(sub_categories[index][0]));
      }

      target.append($("<option></option>").attr("value", 0).text("All"));

      target.val(0);
    });
  }
});