module RailsAdminUserWorkLog
  extend ActiveSupport::Concern

  included do
    rails_admin do
      list do
        filters [:user_id, :branch, :user_team, :forced_end]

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
            Pundit.policy(User.current, UserWorkLog).allow_filter(UserWorkLog)
          end
        end

        field :user_team, :enum do
          enum do
            UserTeam.all.collect {|p| [p.name, p.id]}
          end
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send  "user_team"
          end
          searchable true
          searchable_columns do
            [{:column=>"users.user_team_id", :type=>:enum}]
          end
          sortable "users.user_team_id"
        end
        field :forced_end do
          filterable true
        end
        field :work_start do
          filterable false
        end
        field :work_end do
          filterable false
        end
        field :work_duration do
          pretty_value do
            bindings[:view].list_bindings bindings[:object].send  "time_diff"
          end
          sortable "time_difference"
        end
      end

      edit do
        exclude_fields :user_task_logs, :user_team, :versions, :branch, :added_by, :updated_by
        field :work_start do
          date_format :default
        end

        field :work_end do
          date_format :default
          help false
        end

        field :added_by_id, :hidden do
          default_value do
            bindings[:view]._current_user.id
          end
        end

        field :updated_by_id, :hidden do
          default_value do
            bindings[:view]._current_user.id
          end
        end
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
        field :work_start
        field :work_end
        field :work_duration do
          export_value do
            bindings[:object].send  "time_diff"
          end
        end
        field :branch
      end

      show do
        exclude_fields :added_by_id, :updated_by_id, :versions, :branch, :user_team
        fields :work_start, :work_end, :user

        field :user_task_logs do
          formatted_value do
            bindings[:view].render partial: "user_work_log_task_logs",  locals: { user_work_log: bindings[:object] }
          end

          pretty_value do
            bindings[:view].render partial: "user_work_log_task_logs",  locals: { user_work_log: bindings[:object] }
          end
        end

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
