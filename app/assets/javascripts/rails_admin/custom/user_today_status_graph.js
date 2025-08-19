$(function(){
  if( $('.user_today_status_root_link.active').length && $('.chart-list').length ){
    var series = $('.common_category_key_names').data('key-names');

    var options = {
      seriesColors: ['#5a86d1', '#acbedb', '#dd4949', '#e39233', '#638f59'],
      stackSeries: true,
      captureRightClick: true,
      series: series,
      legend: {
        location: 'n',
        placement: 'outside',
        renderer: $.jqplot.EnhancedLegendRenderer,
        rendererOptions: { seriesToggle: false, numberColumns: 5 },
        show: true,
        showSwatches: true,
        placement: 'outsideGrid'
      },
      axes: {
        yaxis: {
          max: 2,
          show: false,
          showTicks: false,
          tickOptions: {showGridline: false}
        },
        xaxis: { max: 100 }
      }
    }

    var tooltipContentEditorForBar = function(str, seriesIndex, pointIndex, plot){
      var graph_box = $(plot.targetId);
      var point_labels = graph_box.data("point");

      return series[seriesIndex].label + ':<br/>' + point_labels[seriesIndex].percent + ' - ' + point_labels[seriesIndex].time;
    }

    var tooltipContentEditorForPie = function(str, seriesIndex, pointIndex, plot){
      var graph_box = $(plot.targetId);
      var point_labels = graph_box.data("point");

      return series[pointIndex].label + ':<br/>' + point_labels[pointIndex].percent + ' - ' + point_labels[pointIndex].time;
    }

    var createGraph = function(index, element){
      var element_options = {}
      if( $(element).data("value").users != undefined )
        element_options = options;
      else
        element_options = $.extend({title: $(element).data("value").name}, options);

      $(element).data("chart", $.jqplot($(element).attr("id"), $(element).data('values'), element_options));
    }

    var onLabelHoverIn = function(e){
      var graph_container = $(this).closest('.chart-div');
      var chart_container = $(this).parents('.jqplot-target');
      var seriesIndex     = $(this).attr('series-index');
      var highlight_div   = chart_container.children('.jqplot-highlighter-tooltip');

      var point_data  = graph_container.data("point");
      var html_text   = $(this).text() + ':<br/>' + point_data[seriesIndex].percent + ' - ' + point_data[seriesIndex].time

      highlight_div.show();
      highlight_div.css('top', '90px');
      highlight_div.offset({left: e.pageX});
      highlight_div.html(html_text);
    }

    var onLabelHoverOut = function(e){
      var chart_container = $(this).parents('.jqplot-target');

      chart_container.children('.jqplot-highlighter-tooltip').hide();
    }

    var addSeriesIndex = function(){
      $(this).children('td.jqplot-table-legend-label').each(function(index){
        $(this).attr('series-index', index);
      });
    }

    options.highlighter = {
      show: true,
      formatString: '%s:',
      useAxesFormatters:false
    }

    if( $('.chart_type').data('chart-type') ){
      options.height = "100px";
      options.highlighter.tooltipContentEditor = tooltipContentEditorForPie;
      options.seriesDefaults = {
        renderer:$.jqplot.PieRenderer,
        rendererOptions: {
          showDataLabels: true,
          startAngle: 180,
          diameter: 125
        }
      }
    }else{
      options.height = "135px";
      options.highlighter.tooltipContentEditor = tooltipContentEditorForBar;
      options.seriesDefaults = {
        renderer:$.jqplot.BarRenderer,
        shadowAngle: 135,
        rendererOptions: {
          barDirection: 'horizontal',
          highlightMouseDown: true,
          barWidth: 25
        },
        pointLabels: {show: true, formatString: '%d'}
      }
    }

    $(".chart-div").each(createGraph);
    $('tr.jqplot-table-legend').each(addSeriesIndex);
    $('td.jqplot-table-legend-label').hover(onLabelHoverIn, onLabelHoverOut);
    $('.jqplot-event-canvas').mouseleave(onLabelHoverOut);

    $('.loading-graph').html('');
  }
});
