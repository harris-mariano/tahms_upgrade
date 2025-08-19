module RailsAdminUserTaskLog
  extend ActiveSupport::Concern

  included do
    rails_admin do
      list do
        filters [:user_id, :branch, :user_team, :game_id, :category_id, :action_id]

        field :user do
          #needed so that the user table will be joined to all queries
          visible false
          filterable false
          searchable ["users.name"]
          queryable true
        end

        field :user_id, :enum do
          enum do
            User.all.collect{|u| [u.name, u.id]}
          end
          pretty_value do
            deleted_value = I18n.t('labels.deleted', name: bindings[:object].user.name)
            value         = bindings[:object].user.try(:deleted?) ? deleted_value : bindings[:object].user
            bindings[:view].list_bindings value
          end
        end

        field :branch, :enum do
          enum do
            Branch.all.collect {|b| [b.name, b.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].branch
          end
          searchable true
          searchable_columns do
            [{:column=>"users.branch_id", :type=>:enum}]
          end
          sortable "users.branch_id"

          filterable do
            Pundit.policy(User.current, UserTaskLog).allow_filter(UserTaskLog)
          end
        end

        field :user_team, :enum do
          enum do
            UserTeam.all.collect {|p| [p.name, p.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].user_team
          end
          searchable true
          searchable_columns do
            [{:column=>"users.user_team_id", :type=>:enum}]
          end
          sortable "users.user_team_id"
        end

        field :category_id, :enum do
          enum do
            MainCategory.all.collect{ |c| [c.name, c.id] }
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send "category"
          end
        end

        field :action_id, :enum do
          enum do
            SubCategory.all.collect {|s| [s.name, s.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send "action"
          end
        end

        field :game_id, :enum do
          enum do
            Game.all.collect {|g| [g.name, g.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send "game"
          end
        end

        field :task_start do
          filterable false
        end
        field :task_end do
          filterable false
        end
        field :task_duration do
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send "time_diff"
          end
          sortable "time_difference"
        end
        field :task_duration_average do
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send "time_diff_average"
          end
          sortable "time_difference_average"
        end
        field :count
        field :comment do
          searchable false
        end
      end
      
      create do
        configure :user do
          help Proc.new { I18n.t('admin.messages.required_no_change') }
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false, triggered: "user_task_log_user_work_log_id"}, add_class: 'select-trigger'}
          end
        end

        configure :user_work_log do
          help Proc.new { I18n.t('admin.messages.required_no_change') }
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false}, grouping: :user_id}
          end
        end

        configure :category do
          partial "association_select_partial"

          render do
            main = MainCategory.where(en_name: DefaultProperties::MainCategories::WORK).pluck(:id)

            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false, triggered: "user_task_log_action_id", max_target: "user_task_log_count", clear_target: 'user_task_log_game_id', clear_unless: main, disable_target: 'user_task_log_game_id', disable_unless: main, max_unless: main, max_value: 1, valued_target: "user_task_log_count", valued_unless: main, valued_value: 1}, add_class: 'select-trigger select-clear select-disable select-maxified select-value-hide'}
          end
        end

        configure :action do
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false}, grouping: :main_category_id}
          end
        end

        configure :game do
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: true}, allow_blank: "None"}
          end
        end

        field :user do inline_add false; inline_edit false end
        field :user_work_log do inline_add false; inline_edit false end

        field :task_start do
          date_format :default
        end

        field :task_end do
          date_format :default
        end

        field :category do inline_add false; inline_edit false end
        field :action do inline_add false; inline_edit false end
        field :game do inline_add false; inline_edit false end

        field :comment do
          optional_comments = Proc.new { I18n.t('admin.actions.edit.optional_comments') }
          help optional_comments
        end

        field :count do
          html_attributes do
            main = MainCategory.where(en_name: DefaultProperties::MainCategories::WORK).pluck(:id)

            { min: 1, data: {max: 1, max_unless: main} }
          end
        end

        field :added_by_id, :hidden do
          default_value do
            bindings[:view]._current_user.id
          end
        end

        field :updated_by_id, :hidden do
          def value
            bindings[:view]._current_user.id
          end
        end

        exclude_fields :date_deleted_by_user, :user_team, :company, :versions, :branch, :added_by, :updated_by
      end

      edit do
        configure :user do
          partial "association_select_partial"

          help Proc.new { I18n.t('admin.messages.required_no_change') }

          read_only do 
            !bindings[:object].new_record?
          end
        end

        configure :user_work_log do
          partial "association_select_partial"

          help Proc.new { I18n.t('admin.messages.required_no_change') }
          
          read_only do 
            !bindings[:object].new_record?
          end
        end

        configure :category do
          partial "association_select_partial"

          render do
            main = MainCategory.where(en_name: DefaultProperties::MainCategories::WORK).pluck(:id)

            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false, triggered: "user_task_log_action_id", max_target: "user_task_log_count", clear_target: 'user_task_log_game_id', clear_unless: main, disable_target: 'user_task_log_game_id', disable_unless: main, max_unless: main, max_value: 1, valued_target: "user_task_log_count", valued_unless: main, valued_value: 1}, add_class: 'select-trigger select-clear select-disable select-maxified select-value-hide'}
          end
        end

        configure :action do
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: false}, grouping: :main_category_id}
          end
        end

        configure :game do
          partial "association_select_partial"

          render do
            bindings[:view].render :partial => partial.to_s, locals: {field: self, form: bindings[:form], data: {allow_clear: true}, allow_blank: "None"}
          end
        end

        field :user do inline_add false; inline_edit false end
        field :user_work_log do inline_add false; inline_edit false end

        field :task_start do
          date_format :default
        end

        field :task_end do
          date_format :default
        end

        field :category do inline_add false; inline_edit false end
        field :action do inline_add false; inline_edit false end
        field :game do inline_add false; inline_edit false end

        field :comment do
          optional_comments = Proc.new { I18n.t('admin.actions.edit.optional_comments') }
          help optional_comments
        end

        field :count do
          html_attributes do
            main = MainCategory.where(en_name: DefaultProperties::MainCategories::WORK).pluck(:id)

            { min: 1, data: {max: 1, max_unless: main} }
          end
        end

        field :added_by_id, :hidden do
          default_value do
            bindings[:view]._current_user.id
          end
        end

        field :updated_by_id, :hidden do
          def value
            bindings[:view]._current_user.id
          end
        end

        exclude_fields :date_deleted_by_user, :user_team, :company, :versions, :branch, :added_by, :updated_by
      end

      export do
        field :user_id do
          export_value do
            bindings[:object].send("user").try(:name) || "-"
          end
        end
        field :user_team_id do
          export_value do
            bindings[:object].send("user_team").try(:name) || "-"
          end
        end
        field :category_id do
          export_value do
            bindings[:object].send("category").try(:name) || "-"
          end
        end
        field :action_id do
          export_value do
            bindings[:object].send("action").try(:name) || "-"
          end
        end
        field :game_id, :enum do
          export_value do
            bindings[:object].send("game").try(:name) || "-"
          end
        end
        field :comment
        field :count
        field :task_start
        field :task_end
        field :task_duration do
          export_value do
            bindings[:object].send("time_diff") || "-"
          end
        end
        field :branch
      end

      show do
        exclude_fields :added_by, :updated_by

        field :user do
          pretty_value do
            deleted_value = I18n.t('labels.deleted', name: bindings[:object].user.name)
            value         = bindings[:object].user.try(:deleted?) ? deleted_value : bindings[:object].user
            bindings[:view].list_bindings value
          end
        end
      end

      weight 3
    end
  end
end
