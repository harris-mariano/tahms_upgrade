require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminSiteManual
end

module RailsAdmin
  module Config
    module Actions
      class SiteManual < RailsAdmin::Config::Actions::Base
        RailsAdmin::Config::Actions.register(self)

        register_instance_option :root? do
          true
        end

        register_instance_option :breadcrumb_parent do
          nil
        end

        register_instance_option :pjax? do
          false
        end

        register_instance_option :http_methods do
          [:get, :post, :delete]
        end

        register_instance_option :route_fragment do
          'manuals'
        end

        register_instance_option :link_icon do
          'fa fa-book'
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :controller do
          Proc.new do
            @messages = []

            if request.delete?
              raise Pundit::NotAuthorizedError unless can_edit?(:site_manual)

              if manual = Manual.where(id: params[:id]).first
                if locale = params[:locale]
                  if locale.to_sym == :en
                    manual.remove_en_file!
                  elsif locale.to_sym == :ja
                    manual.remove_ja_file!
                  end
                else
                  manual.destroy
                end
              end

              redirect_to site_manual_path
            elsif request.post?
              raise Pundit::NotAuthorizedError unless can_edit?(:site_manual)

              unless params[:manual].blank?
                manual = Manual.find_or_initialize_by(id: params[:manual][:id])
                manual.version = params[:manual][:version]
                manual.active_flag = params[:manual][:active_flag]

                if manual.valid?
                  begin
                    Manual.transaction do
                      manual.save_file_data(:en, params[:manual][:en_file])
                      manual.save_file_data(:ja, params[:manual][:ja_file])
                      manual.save!
                    end
                    render json: manual.as_json(only: [:id, :version])
                  rescue => error
                    if error.is_a?(ActiveRecord::StatementInvalid)
                      message = error.to_s.encode("UTF-8", :invalid=>:replace, :replace=>"?")[0..200].sub("Mysql2::Error: ", "")

                      render json: ["MYSQL: #{message[0...(message.index(":"))]}"], status: API::ResponseCodes::ACTIVERECORD_MYSQL
                    elsif error.is_a?(NotFoundException) || error.is_a?(ActiveRecord::RecordInvalid) || error.is_a?(ActiveRecord::RecordNotSaved)
                      render json: manual.errors.full_messages, status: API::ResponseCodes::VALIDATION_FAILED
                    else
                      raise error
                    end
                  end
                else
                  render json: manual.errors.full_messages, status: API::ResponseCodes::VALIDATION_FAILED
                end
              else
                redirect_to site_manual_path
              end
            else
              unless params[:purpose] == Admin::SiteManual::DOWNLOAD_PURPOSE
                @manuals = Manual.order("created_at DESC").page(params[:page]).per(Pagination::DEFAULT)
                @manual = Manual.new(active_flag: Manual::INACTIVE)
              end

              respond_to do |format|
                format.html
                format.js
                format.pdf do
                  if manual = Manual.where(id: params[:id]).first
                    locale = (params[:locale] || I18n.locale).to_s

                    if manual.send("#{locale}_file_data").blank?
                      redirect_to site_manual_path
                    else
                      send_data manual.send("#{locale}_file_data"), type: manual.send("#{locale}_content_type"), filename: "#{I18n.t('project_title')}_#{Manual.model_name.human}_#{manual.version}_#{locale}.pdf"
                    end
                  else
                    flash[:system] = I18n.t('messages.cannot_find_manual')
                    redirect_to site_manual_path
                  end
                end
              end
            end
          end
        end
      end
    end
  end
end
