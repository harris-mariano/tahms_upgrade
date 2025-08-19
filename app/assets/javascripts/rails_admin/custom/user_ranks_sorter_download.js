var csv_download = function(event){
  var url = $(this).attr('href');
  var filters = $("#user_ranks_filters").clone();
  var form = $('<form action="' + url + '" method="POST"></form>');
  var token = $('meta[name="csrf-token"]').attr('content');

  form.append("<input name='authenticity_token' value='" + token + "' />");
  form.append(filters);
  form.submit();

  return false;
}

var sorter = function(event){
  var target = $(this);
  var sorter = $('#sort');
  var filter = sorter.closest('.dual-filter-export-form');

  var direction = target.data('direction')

  if(target.hasClass("current")){
    if(target.data('direction') == CONSTANTS.SORT.ASCENDING){
      direction = CONSTANTS.SORT.DESCENDING
    } else {
      direction = CONSTANTS.SORT.ASCENDING
    }
  }

  sorter.val(target.data('sort')).change();
  filter.append($('<input>').attr('name', 'direction').attr('type', 'hidden').val(direction));

  filter.submit()
}

$(function(){
  /* Document CSV AJAX*/
  if($('.user_ranks_root_link.active').length){
    $(".csv-remote-download").click(csv_download);
    $('.sortable').click(sorter); 
  }
});
