Backbone.View::pad = (number, size) ->
  number = number.toString();

  if number.length < size
    while (number.length < size)
      number = "0" + number

  return number;

Backbone.View::toDurationString = (duration_int) ->
  if duration_int > 0
    hours   = Math.floor(duration_int / 3600)
    minutes = Math.floor((duration_int - (hours * 3600)) / 60)
    seconds = duration_int - (hours * 3600) - (minutes * 60)

    time    = @pad(hours, 2) + ':' + @pad(minutes, 2) + ':' + @pad(seconds, 2)

    return time;
  else
    return "00:00:00";

Backbone.View::toTimeDuration = (start_date, end_date) ->
  moment_start = moment.parseZone(start_date)
  moment_end   = moment.parseZone(end_date)
  format       = if moment_start.format("LL") && moment_end.format("LL") then 'HH:mm:ss' else 'LL HH:mm:ss'

  return "#{moment_start.format(format)} - #{moment_end.format(format)}"

Backbone.View::removeOverlay = (element) ->
  element.find('#overlay-cover').remove()

Backbone.View::createOverlay = (element) ->
  if element.find('#overlay-cover').length == 0
    overlay  = $('<div>').prop('id', 'overlay-cover')

    overlay.css
      'position': 'absolute'
      'top': '0'
      'left': '0'
      'bottom': '0'
      'right': '0'
      'backgroundColor': '#E6E9ED'
      'opacity': '0.5'

    overlay.appendTo element
