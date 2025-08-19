require 'rails_admin/config/actions'
require 'rails_admin/config/actions/base'

module RailsAdminPermissionSettings
end

module RailsAdmin
  module Config
    module Actions
      class PermissionSettings < RailsAdmin::Config::Actions::Base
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
          [:get, :post]
        end

        register_instance_option :route_fragment do
          'permission_settings'
        end

        register_instance_option :link_icon do
          'fa fa-briefcase'
        end

        register_instance_option :visible? do
          false
        end

        register_instance_option :controller do
          Proc.new do
            @objects = UserGroup.includes(:permissions, :users).page(params[:page]).per(10)
            @object  = Permission.new(permit: Permission::HIDE_PERMIT, access_all_branch: false)

            @groups     = UserGroup.all
            @groupings  =  @objects.map{|g| [g.id, []]}.to_h.merge(User.select(:name,:id,:user_group_id).group_by{ |u| u.user_group_id })

            if request.post?
              permitted_params = params.require(:permission).permit(:id, :key, :category, :permit, :access_all_branch, :user_group_id)

              @object = if permitted_params[:id].present?
                Permission.find(permitted_params[:id])
              elsif retrieved = Permission.where(category: permitted_params[:category], key: permitted_params[:key], user_group_id: permitted_params[:user_group_id]).first
                retrieved
              else
                Permission.new(permit: Permission::HIDE_PERMIT, access_all_branch: false)
              end

              @object.assign_attributes(permitted_params.except(:id))
              @object.save if @object.valid?
            end

            respond_to do |format|
              format.html
              format.js
            end
          end
        end
      end
    end
  end
end
