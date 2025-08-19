#= require_self
#= require ./tasktimer_constants
#= require_tree ./templates
#= require_tree ./models
#= require_tree ./views
#= require_tree ./routers
#= require ./views/view_helpers

window.Tasktimer =
  Models: {}
  Collections: {}
  Routers: {}
  Views: {}
  initialize: ->
    new Tasktimer.Routers.UserWorkLogsRouter()
    Backbone.history.start()
