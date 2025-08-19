$(function() {
	initBIP();
});

$(window).bind('page:change', function() {
	initBIP();
});

function initBIP() {
	$('.best_in_place').best_in_place();
};