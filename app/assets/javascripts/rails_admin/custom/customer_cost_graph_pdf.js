function subcategory_scope(){
  var action_names     = $('.subcategory_pdf_data').data('action-names');
  var total_cost_data  = $('.subcategory_pdf_data').data('total-cost');

  for(i = 0; i < total_cost_data.length; i++){
    total_cost_data[i] = parseFloat(total_cost_data[i]);
  }

  $(document).ready(function(){
    $.jqplot.config.enablePlugins = true;

    plot1 = $.jqplot('customer-cost-chart-area', [total_cost_data], {
      animate: false,
      width: "100%",
      seriesDefaults:{
        renderer:$.jqplot.BarRenderer,
        pointLabels: { show: true }
      },
      legend: { 
        show: true, 
        location: 'n', 
        placement: 'insideGrid',
        marginLeft: 300,
        showSwatches: true,
        labels: ["Cash out"]
      },
      axes: {
        xaxis: {
          renderer: $.jqplot.CategoryAxisRenderer,
          labelRenderer: $.jqplot.CanvasAxisLabelRenderer,
          tickRenderer: $.jqplot.CanvasAxisTickRenderer,
          tickOptions: { angle: 60 },
          ticks: action_names
        },
        yaxis: {
          pad: 1.001,
          label: "Cash out",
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
        }
      }
    });
  });
}

function non_subcategory_scope(){
  var line_data = $('.non_subcategory_pdf_data').data('line');
  var bar_data  = $('.non_subcategory_pdf_data').data('bar');

  for(i = 0; i < line_data.length; i++){
    line_data[i][1] = parseFloat(line_data[i][1]);
    bar_data[i][1] = parseFloat(bar_data[i][1]);
  }

  $(document).ready(function () {
    plot1 = $.jqplot("customer-cost-chart-area", [bar_data, line_data], {
      animate: false,
      animateReplot: false,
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
        labels: ["Cash out", "一通原価"]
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
          tickOptions: { angle: 90, fontSize: '8pt' }
        },
        yaxis: {
          pad: 1.01,
          label: "Cash out",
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
          label: "一通原価",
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
      }
    });
  }); 
};

$(function(){    
    if( $('.subcategory_pdf_data').length ){
      subcategory_scope()
    }else if($('.non_subcategory_pdf_data').length){
      non_subcategory_scope()
    } 
});      