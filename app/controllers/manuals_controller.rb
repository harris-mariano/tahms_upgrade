class ManualsController < ApplicationController
  def show
    if manual = Manual.where(id: params[:id]).first
      if manual.active_flag == Manual::INACTIVE && !can_view?(:site_manual)
        flash[:system] = I18n.t('messages.cannot_find_manual')
        redirect_to root_path
      else
        locale = (params[:locale] || I18n.locale).to_s

        if manual.send("#{locale}_file_data").blank?
          redirect_to :back
        else
          send_data manual.send("#{locale}_file_data"), type: manual.send("#{locale}_content_type"), filename: "#{I18n.t('project_title')}_#{Manual.model_name.human}_#{manual.version}_#{locale}.pdf"
        end
      end
    else
      flash[:system] = I18n.t('messages.cannot_find_manual')
      redirect_to root_path
    end
  rescue
    flash[:system] = I18n.t('messages.cannot_find_manual')
    redirect_to root_path
  end

  def self.i18n_key
    'activerecord.models.manual.other'
  end
end
