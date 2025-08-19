# Be sure to restart your server when you modify this file.

# Version of your assets, change this if you want to expire all your assets.
Rails.application.config.assets.version = '1.0'

# Precompile additional assets.
# application.js, application.css, and all non-JS/CSS in app/assets folder are already added.
# Rails.application.config.assets.precompile += %w( search.js )
Rails.application.config.assets.precompile += %w( i18n.js translations.js )
Rails.application.config.assets.precompile += %w( rails_admin/rails_admin_custom.css jquery.js )
Rails.application.config.assets.precompile += %w( rails_admin/custom/theming.css )
Rails.application.config.assets.precompile += %w( rails_admin/custom/ui.js )
Rails.application.config.assets.precompile += %w( pdf.js )
Rails.application.config.assets.precompile += %w( pdf.css )
Rails.application.config.assets.precompile += %w(
  jqplot/jquery.jqplot.min.js
  jqplot/jqplot.pointLabels.min.js
  jqplot/jqplot.barRenderer.min.js
  jqplot/jqplot.canvasAxisLabelRenderer.min.js
  jqplot/jqplot.canvasAxisTickRenderer.min.js
  jqplot/jqplot.canvasTextRenderer.min.js
  jqplot/jqplot.categoryAxisRenderer.js
  jqplot/jqplot.dateAxisRenderer.min.js
  jqplot/jqplot.enhancedLegendRenderer.min.js
  jqplot/jqplot.highlighter.min.js
  jqplot/jqplot.logAxisRenderer.js
  jqplot/jqplot.pieRenderer.min.js
)

Rails.application.config.assets.precompile += %w( data_tables.min.css )
Rails.application.config.assets.precompile += %w( fixed_columns.min.css )
Rails.application.config.assets.precompile += %w( data_tables.min.js )
Rails.application.config.assets.precompile += %w( fixed_columns.min.js )
