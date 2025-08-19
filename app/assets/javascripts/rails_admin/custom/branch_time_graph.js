$(document).ready(function(){
  if($(".branch_time_graph_root_link.active").length){
    var totals    = $('.branch_time_graph_data').data('totals');
    var averages  = $('.branch_time_graph_data').data('averages');
    var medians   = $('.branch_time_graph_data').data('medians');
    
    if ($('.branch_time_graph_data').data('hash-size') <= 4){ 
      var barWidth  = 150
    }else{
      var barWidth  = null      //set to null to calculate automatically
    } 
  
    var formattedValues = $('.branch_time_graph_data').data('formatted-values');

    var options = {
      legend: {
        show: true,
        location: 'n',
        renderer: $.jqplot.EnhancedLegendRenderer,
        rendererOptions: {
          seriesToggle: 'fast',
          numberColumns: 5,
          seriesToggleReplot: { resetAxes: true }
        },
        show: true,
        showSwatches: true,
        placement: 'outsideGrid'
      },
      seriesColors: ["#7FDFF6", "#FF8E8B", "#4ECE99"],
      series: [
        {
          label: I18n.t("labels.branch_time_graph.total"),
          renderer:$.jqplot.BarRenderer,
          rendererOptions:{
            barWidth: barWidth,
            highlightMouseDown: true
          }
        },
        {
          label: I18n.t("labels.branch_time_graph.average"),
          yaxis:'y2axis'
        },
        {
          label: I18n.t("labels.branch_time_graph.median"),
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
          }
        },
        yaxis: {
          autoscale:true,
          labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
          tickRenderer: $.jqplot.CanvasAxisTickRenderer,
          ticks: [
            [0, ' 00:00:00'],
            [$('.branch_time_graph_data').data('max-vaxis1')/4, $(".branch_time_graph_data").data("vaxis1-string-op1")],
            [$('.branch_time_graph_data').data('max-vaxis1')/2, $(".branch_time_graph_data").data("vaxis1-string-op2")],
            [(3 * $('.branch_time_graph_data').data('max-vaxis1'))/4, $(".branch_time_graph_data").data("vaxis1-string-op3")],
            [$('.branch_time_graph_data').data('max-vaxis1'), $(".branch_time_graph_data").data("vaxis1-string-op4")]
          ],
          tickOptions: {
            angle: 45
          }
        },
        y2axis: {
          autoscale:true,
          labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
          tickRenderer: $.jqplot.CanvasAxisTickRenderer,
          ticks: [
            [0, ' 00:00:00'],
            [$('.branch_time_graph_data').data('max-vaxis2')/4, $(".branch_time_graph_data").data("vaxis2-string-op1")],
            [$('.branch_time_graph_data').data('max-vaxis2')/2, $(".branch_time_graph_data").data("vaxis2-string-op2")],
            [(3 * $('.branch_time_graph_data').data('max-vaxis2'))/4, $(".branch_time_graph_data").data("vaxis2-string-op3")],
            [$('.branch_time_graph_data').data('max-vaxis2'), $(".branch_time_graph_data").data("vaxis2-string-op4")]
          ],
          tickOptions: {
            angle: -45
          }
        }
      },
      highlighter: {
        show: true,
        tooltipContentEditor: function(str, seriesIndex, pointIndex, plot){
          return formattedValues[pointIndex][seriesIndex]
        },
        formatString: '%s:'
      }
    }
    if ($('.branch_time_graph_data').data('hash-size') > 0){ 
      var plot = $.jqplot('chart_container', [totals, averages, medians], options);
      $(window).resize(function() {
        plot.replot( { resetAxes: true } );
      });
    }
  }
});