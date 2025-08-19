function subcategory_scope(){
  var action_names     = $('.subcategory_html_data').data('action-names');
  var total_cost_data  = $('.subcategory_html_data').data('total-cost');

  for(i = 0; i < total_cost_data.length; i++){
    total_cost_data[i][1] = parseFloat(total_cost_data[i][1]);
  }

  $(document).ready(function(){
    $('html,body').animate({
      scrollTop: $("#customer-cost-chart-area").offset().top - 200
    }, 500, function(){
      plot1 = $.jqplot("customer-cost-chart-area", [total_cost_data], {
        animate: true,
        animateReplot: true,
        cursor: {
          show: true,
          zoom: true,
          looseZoom: true,
          showTooltip: false
        },
        legend: {
          show: true,
          location: 'n',
          placement: 'insideGrid',
          marginLeft: 300,
          showSwatches: true,
          labels: [I18n.t("labels.customer_cost_graph.cash_out")]
        },
        series:[
          {
            pointLabels: { ypadding: 2 },
            renderer: $.jqplot.BarRenderer,
            showHighlight: true,
            rendererOptions: {
              animation: { speed: 2500 },
              barWidth: 15,
              barPadding: -15,
              barMargin: 0,
              highlightMouseOver: false
            }
          }
        ],
        axesDefaults: { pad: 0 },
        axes: {
          xaxis: {
            renderer: $.jqplot.CategoryAxisRenderer,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: { angle: 60 }
          },
          yaxis: {
            pad: 1.01,
            label: I18n.t("labels.customer_cost_graph.cash_out"),
            autoscale: true,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: {
              angle: 30,
              markSize: 10,
              formatter: function (format, value) {
                if (value < 0) {
                  return ' ';
                } else {
                  return value.toFixed(2);
                }
              }
            },
            rendererOptions: { forceTickAt0: true }
          }
        },
        highlighter: {
          show: true,
          showLabel: true,
          tooltipAxes: 'y',
          sizeAdjust: 7.5 ,
          tooltipLocation : 'nw',
          useAxesFormatters: false,
          tooltipContentEditor: function(str, seriesIndex, pointIndex, jqPlot) {
            if(total_cost_data[pointIndex] != null && action_names[pointIndex] != null){
              return action_names[pointIndex] + ": &#165;" + total_cost_data[pointIndex][1];
            } else {
              return "(" + seriesIndex +", " + pointIndex + ")";
            }
          }
        }
      });

      $(window).resize(function() {
        plot1.replot( { resetAxes: true } );
      });
    });
  });
}

function non_subcategory_scope(){
  var line_data = $('.non_subcategory_html_data').data('line');
  var bar_data  = $('.non_subcategory_html_data').data('bar');

  for(i = 0; i < line_data.length; i++){
    line_data[i][1] = parseFloat(line_data[i][1]);
    bar_data[i][1] = parseFloat(bar_data[i][1]);
  }

  $(document).ready(function () {
    $('html,body').animate({
      scrollTop: $("#customer-cost-chart-area").offset().top - 200
    }, 500, function(){
      plot1 = $.jqplot("customer-cost-chart-area", [bar_data, line_data], {
        animate: true,
        animateReplot: true,
        cursor: {
          show: true,
          zoom: true,
          looseZoom: true,
          showTooltip: false
        },
        legend: {
          show: true,
          location: 's',
          placement: 'outsideGrid',
          marginLeft: 300,
          showSwatches: true,
          labels: [I18n.t("labels.customer_cost_graph.cash_out"), I18n.t("labels.customer_cost_graph.item_cost")]
        },
        series:[
          {
            pointLabels: { ypadding: 2 },
            renderer: $.jqplot.BarRenderer,
            showHighlight: true,
            rendererOptions: {
              animation: { speed: 2500 },
              barWidth: 15,
              barPadding: -15,
              barMargin: 0,
              highlightMouseOver: false
            }
          },
          {
            yaxis: 'y2axis',
            rendererOptions: {
              animation: { speed: 2000 }
            }
          }
        ],
        axesDefaults: { pad: 0 },
        axes: {
          xaxis: {
            renderer: $.jqplot.CategoryAxisRenderer,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: { angle: 60 }
          },
          yaxis: {
            pad: 1.01,
            label: I18n.t("labels.customer_cost_graph.cash_out"),
            autoscale: true,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: {
              angle: 30,
              markSize: 10,
              formatter: function (format, value) {
                if (value < 0) {
                  return ' ';
                } else {
                  return value.toFixed(2);
                  //return value > 999 ? (value/1000).toFixed(1) + 'k' : value.toFixed(2)
                }
              }
            },
            rendererOptions: { forceTickAt0: true }
          },
          y2axis: {
            pad: 1.01,
            label: I18n.t("labels.customer_cost_graph.item_cost"),
            autoscale:true,
            labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
            tickRenderer: $.jqplot.CanvasAxisTickRenderer,
            tickOptions: {
              angle: 30,
              markSize: 10,
              formatter: function (format, value) {
                if (value < 0) {
                  return ' ';
                } else {
                  return value.toFixed(2);
                }
              }
            },
            rendererOptions: {
              alignTicks: true,
              forceTickAt0: true
            }
          }
        },
        highlighter: {
          show: true,
          showLabel: true,
          tooltipAxes: 'y',
          sizeAdjust: 7.5 ,
          tooltipLocation : 'nw',
          useAxesFormatters: false,
          tooltipContentEditor: function(str, seriesIndex, pointIndex, jqPlot) {
            (seriesIndex == 0) ? source_data = bar_data : source_data = line_data

            if(group = source_data[pointIndex]){
              return group[0] + ": &#165;" + group[1];
            } else {
              return "(" + seriesIndex +", " + pointIndex + ")";
            }
          }
        }
      });

      $(window).resize(function() {
        plot1.replot( { resetAxes: true } );
      });
    });
  });
};

$(function(){
    if( $('.subcategory_html_data').length ){
      subcategory_scope()
    }else if($('.non_subcategory_html_data').length){
      non_subcategory_scope()
    }
});
