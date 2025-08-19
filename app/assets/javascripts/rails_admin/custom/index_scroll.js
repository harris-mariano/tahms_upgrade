$(document).on('rails_admin.dom_ready', function(){
  if($("li[data-model=user_task_log]").hasClass("active") || $("li[data-model=user_work_log]").hasClass( "active" ) || $("li[data-model=work_logs_ratio]").hasClass( "active") || $("li[data-model=user]").hasClass('active')){
    var $table = $('#bulk_form').find('table');
    var table = $table[0];

    if (!table || $table.hasClass('js-horiz-scroll')) { return; }

    $table.addClass('js-horiz-scroll table-hover');

    var tableWrapper = document.createElement('DIV');
    tableWrapper.style.overflowX = 'auto';
    tableWrapper.style.marginBottom = table.style.marginBottom;
    table.style.marginBottom = '0';
    table.parentElement.insertBefore(tableWrapper, table);
    tableWrapper.appendChild(table);
    tableWrapper.className='scrollbar-rail'
    $('.scrollbar-rail').scrollbar({ "showArrows": true, "scrollx": "advanced", "scrolly": "advanced" });

    $('body').css('overflow-x', 'hidden');
  }
});
