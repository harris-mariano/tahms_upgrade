MutationObserver = window.MutationObserver || window.WebKitMutationObserver;

var observer = new MutationObserver(function(mutations, observer) {
  var today = new Date();
  var first_of_month = new Date(today.getFullYear(), today.getMonth(), 1);
  var first_of_week = moment().day(1);

  $('#click-today').click(function(){
    $("#to").val(moment(today).format('MM/DD/YYYY'));
    $("#from").val(moment(today).format('MM/DD/YYYY'));
  });

  $('#click-this-week').click(function(){
    $("#to").val(moment(today).format('MM/DD/YYYY'));
    $("#from").val(moment(first_of_week).format('MM/DD/YYYY'));
  });

  $('#click-this-month').click(function(){
    $("#to").val(moment(today).format('MM/DD/YYYY'));
    $("#from").val(moment(first_of_month).format('MM/DD/YYYY'));
  });

  $('#click-last-month').click(function(){
    var first_of_last_month = new Date(today.getFullYear(), today.getMonth() - 1, 1);
    var last_of_last_month = new Date(today.getFullYear(), today.getMonth(), 0);

    $("#to").val(moment(last_of_last_month).format('MM/DD/YYYY'));
    $("#from").val(moment(first_of_last_month).format('MM/DD/YYYY'));
  });
});

// define what element should be observed by the observer
// and what types of mutations trigger the callback
observer.observe(document, {
  subtree: true,
  attributes: true
});
