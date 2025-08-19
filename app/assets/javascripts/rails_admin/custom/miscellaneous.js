$(function(){
  $('[data-toggle="tooltip"]').tooltip();
  $("[name='settings[locale]']").on('change', currentLocaleChanged)

  $(document).one('pjax:end', topAdminLinkClicked);
});

$(document).on("pjax:popstate", function(){
  $(document).one('pjax:end', topAdminLinkClicked);
});

function currentLocaleChanged(event){
  $(event.target).closest(".setting-section").submit();
}

function topAdminLinkClicked(event){
  $(".root_link").removeClass("selected")
  $(".root_link a[href='" + location.pathname +"']").closest(".root_link").addClass("selected");
}