$(function(){
  if($('.normal-common-category-names').length && $('.normal-data').length && $('.chart-div').length){
    var series = $('.normal-common-category-names').data('key-names');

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
      var element_options = $.extend({title: $(element).data("value").name}, options);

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

    options.height = "400px";
    options.highlighter.tooltipContentEditor = tooltipContentEditorForPie;
    options.seriesDefaults = {
      renderer:$.jqplot.PieRenderer,
      rendererOptions: {
        showDataLabels: true,
        startAngle: 180
      }
    }

    $(document).ready(function(){

      $(".chart-div").each(createGraph);
      $('.chart-div tr.jqplot-table-legend').each(addSeriesIndex);
      $('.chart-div td.jqplot-table-legend-label').hover(onLabelHoverIn, onLabelHoverOut);

      $('.loading-graph').html('');

      var totals    = $('.normal-data').data('totals');
      var averages  = $('.normal-data').data('averages');
      var medians   = $('.normal-data').data('medians');

      var formattedValues = $('.normal-data').data('formatted-values');

      var labels = {total_count: I18n.t("labels.total_count"), average_time: I18n.t("labels.average_time_summary"), median_time: I18n.t("labels.median_time")}

      var tick_limit = $('.normal-data').data('tick-limit');
      var divided = Math.round(tick_limit / 4)
      var list_ticks = $.unique([0, (divided * 1), (divided * 2), (divided * 3), (divided * 4)]);
      var yaxs_ticks = $.map(list_ticks, function(n, i){ return [[n, duration_string(n)]]});

      var options = {
        legend: {
          show: true,
          location: 'n',
          renderer: $.jqplot.EnhancedLegendRenderer,
          rendererOptions: {
            seriesToggle: 'fast',
            numberColumns: 5,
            drawBaseline: false,
            seriesToggleReplot: { resetAxes: true }
          },
          show: true,
          showSwatches: true,
          placement: 'outsideGrid',
          marginBottom: '70px'
        },
        height: "500px",
        seriesColors: ["#7FDFF6", "#FF8E8B", "#4ECE99"],
        series: [
          {
            label: labels.total_count,
            renderer:$.jqplot.BarRenderer,
            rendererOptions:{
              highlightMouseDown: true,
              barWidth: 15
            }
          },
          {
            label: labels.average_time,
            yaxis:'y2axis'
          },
          {
            label: labels.median_time,
            linePattern: 'dashed',
            yaxis:'y2axis'
          }
        ],
        axes: {
          xaxis: {
            renderer: $.jqplot.CategoryAxisRenderer,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: {
              showGridline: false,
              angle: -45
            },
            label: labels.total_count,
            showLabel: false
          },
          yaxis: {
            autoscale:true,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            numberTicks: 5,
            tickOptions: {
              angle: 0
            },
            label: labels.average_time,
            showLabel: false
          },
          y2axis: {
            autoscale:true,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            ticks: yaxs_ticks,
            numberTicks: 5,
            tickOptions: {
              angle: -45
            },
            label: labels.median_time,
            showLabel: false
          }
        },
        highlighter: {
          show: true,
          tooltipContentEditor: function(str, seriesIndex, pointIndex, plot){
            return totals[pointIndex][0] + ":<br/> " + formattedValues[pointIndex][seriesIndex]
          },
          formatString: '%s:'
        }
      }
      if($('.normal-data').data('tick-limit') > 0){
        plot = $.jqplot('chart_container', [totals, averages, medians], options);

        replotForHideAxes(plot);

        $(window).resize(function() {
          plot.replot( { resetAxes: true } );
        });
      }
    });
  }
});
