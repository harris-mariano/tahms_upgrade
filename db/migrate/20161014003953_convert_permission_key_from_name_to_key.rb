class ConvertPermissionKeyFromNameToKey < ActiveRecord::Migration
  def up
    Permission.all.each do |permission|
      begin
        object = case permission.category
        when Permission::MODEL_CATEGORY
          permission.key.classify.constantize
        when Permission::ADMIN_CATEGORY
          RailsAdmin::Config::Actions.find(permission.key.to_sym)
        when Permission::FRONT_CATEGORY
          "#{permission.key}_controller".classify.constantize rescue nil
        end

        permission.update(key: object.permission_key) unless object.nil?
      rescue
        permission.destroy rescue nil
      end
    end
  rescue
  end

  def down
    Permission.all.each do |permission|
      begin
        key = case permission.category
        when Permission::MODEL_CATEGORY
          permission.key.classify.constantize.name
        when Permission::ADMIN_CATEGORY
          RailsAdmin::Config::Actions.find(permission.key.to_sym).key
        when Permission::FRONT_CATEGORY
          permission.key.classify.constantize.controller_name
        end

        permission.update(key: key)
      rescue
        permission.destroy rescue nil
      end
    end
  end
end
