require Rails.root.join('lib', 'patch', 'rails_admin_index_patch.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_delete_patch.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_action_base.rb')

%w( accomplishment_statistics admin_settings branch_time_graph current_work_status customer_cost_graph game_statistics
rails_admin_human_cost_matrix rails_admin_site_manual rails_admin_user_today_status rails_admin_user_ranks
set_order sub_category_statistics rails_admin_permission_settings rails_admin_remove_lock work_logs_ratio work_log_tsv ).each do |file|
  require Rails.root.join('lib', 'rails_admin', 'actions', "#{file}.rb")
end
# Dir[Rails.root.join('lib', 'rails_admin', 'actions', "*.rb")].each{|file| require file }


RailsAdmin.config do |config|
  config.main_app_name = ["TAHMS"]
  config.excluded_models = ["Setting", "BranchGame", "BranchSubCategory", "Manual", "Permission"]
  config.total_columns_width = 2000

  ## == Devise ==
  config.authenticate_with do
    warden.authenticate! scope: :user
  end
  config.current_user_method(&:current_user)
  # config.authorize_with :cancan, AdminAbility
  ## == Pundit ==
  config.authorize_with :pundit
  config.audit_with :paper_trail, 'UserWorkLog', 'PaperTrail::Version'
  config.audit_with :paper_trail, 'UserTaskLog', 'PaperTrail::Version'

  module RailsAdmin
    module Config
      module Actions
        class Publish < RailsAdmin::Config::Actions::Base
          RailsAdmin::Config::Actions.register(self)
        end
      end
    end
  end

  PAPER_TRAIL_AUDIT_MODEL = ['UserWorkLog', 'UserTaskLog']

  config.actions do
    index
    user_today_status
    accomplishment_statistics
    game_statistics
    user_ranks
    sub_category_statistics
    current_work_status
    customer_cost_graph
    branch_time_graph
    site_manual
    permission_settings
    remove_lock
    human_cost_matrix do
      only [HumanCost]
    end
    admin_settings
    work_logs_ratio
    work_log_tsv
    new do
      except [MainCategory, SystemNotification]
    end
    export
    bulk_delete do
      except [MainCategory, SystemNotification]
    end
    show
    edit do
      except [MainCategory, SystemNotification]
    end
    delete do
      except [MainCategory, SystemNotification]
    end
    set_order do
      only [SubCategory, Game]
    end

    history_index do
      only PAPER_TRAIL_AUDIT_MODEL
    end
    history_show do
      only PAPER_TRAIL_AUDIT_MODEL
    end

  end

  config.model "PaperTrail::Version" do
    visible false
  end

  config.model "PaperTrail::VersionAssociation" do
    visible false
  end
end

#REDEFINE RAILS_ADMIN CONSTANT
if RailsAdmin::CSVConverter.const_defined?("TARGET_ENCODINGS")
  encodings = RailsAdmin::CSVConverter::TARGET_ENCODINGS - ["UTF-7"]
  RailsAdmin::CSVConverter.send(:remove_const, "TARGET_ENCODINGS")
  RailsAdmin::CSVConverter.const_set("TARGET_ENCODINGS", encodings)
end

require Rails.root.join('lib', 'patch', 'rails_admin_papertrail_auditing_adapter.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_datetime_patch.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_application_helper.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_main_controller_patch.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_statement_builder.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_history_index.rb')
require Rails.root.join('lib', 'patch', 'rails_admin_history_show.rb')
