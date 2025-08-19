# Place all the behaviors and hooks related to the matching controller here.
# All this logic will automatically be available in application.js.
# You can use CoffeeScript in this file: http://coffeescript.org/

setUpSetting = () ->
  $("[name=timezone]").on('change', onChangeSetting)
  $("[name=locale]").on('change', onChangeSetting)

onChangeSetting = (event) ->
  enclosure = $(event.target).closest(".setting-section")
  indicator = enclosure.find '.result-icon'
  load_icon = enclosure.find '.loading-icon'
  url_path  = enclosure.data 'path'
  value     = $("[name=#{event.target.name}]:checked").val()

  load_icon.removeClass(load_icon.data('icon')).addClass(load_icon.data('load'))
  indicator.hide().stop().css({opacity:'100'}).removeClass(indicator.data('fail')).removeClass(indicator.data('done')).removeClass('text-success').removeClass('text-danger')

  $.ajax({
    type: "POST",
    url: url_path,
    data: { _method: "PUT", settings: value }
  }).done(onSuccessChangeSetting).fail(onErrorChangeSetting).always(onCompleteChangeSetting)

onSuccessChangeSetting = (data) ->
  $.each Object.keys(data), (i, item) ->
    enclosure = $("##{item}-settings")
    indicator = enclosure.find '.result-icon'

    indicator.removeClass(indicator.data('fail')).addClass(indicator.data('done')).addClass('text-success')
    indicator.show 500, () -> hideSettingIndicator(item)

    enclosure.data 'original', data[item]

    $("[name=#{item}]").each (index, element) ->
      $(element).prop('checked', true) if $(element).val() == data[item]

onErrorChangeSetting = (event) ->
  $.each Object.keys(event.responseJSON), (i, item) ->
    alert(event.responseJSON[item]);

    enclosure = $("##{item}-settings")
    indicator = enclosure.find '.result-icon'
    load_icon = enclosure.find '.loading-icon'
    value     = enclosure.data "original"

    indicator.removeClass(indicator.data('done')).addClass(indicator.data('fail')).addClass('text-danger')
    load_icon.removeClass(load_icon.data('load')).addClass(load_icon.data('icon'))
    indicator.show 500, () -> hideSettingIndicator(item)

    $("[name=#{item}]").each (index, item) ->
      $(item).prop('checked', true) if $(item).val() == value

onCompleteChangeSetting = (data) ->
  $.each Object.keys(data), (i, item) ->
    enclosure = $("##{item}-settings")
    load_icon = enclosure.find '.loading-icon'

    load_icon.removeClass(load_icon.data('load')).addClass(load_icon.data('icon'))

    if item == "locale"
      window.onbeforeunload = null
      window.location.reload()

hideSettingIndicator = (key) =>
  enclosure = $("##{key}-settings")
  indicator = enclosure.find '.result-icon'

  indicator.fadeOut 5000, () ->
    indicator.removeClass(indicator.data('fail')).removeClass(indicator.data('done')).removeClass('text-success').removeClass('text-danger').hide()


$ ->
  setUpSetting()
