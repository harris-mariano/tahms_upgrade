module RailsAdminManual
  extend ActiveSupport::Concern

  included do
    rails_admin do
      edit do
        exclude_fields :updated_at, :created_at, :en_filename, :en_content_type, :en_file_size, :ja_filename, :ja_content_type, :ja_file_size
        field :en_file_data do
          partial "file_upload_column"
        end
        field :ja_file_data do
          partial "file_upload_column"
        end
        configure :active_flag do
          partial "active_flag_select"
        end
      end

      list do
       exclude_fields :updated_at, :created_at, :en_file_file_name, :en_file_content_type, :en_file_file_size, :ja_file_file_name, :ja_file_content_type, :ja_file_file_size

        field :version
        # field :en_file do
#           pretty_value do
#             "-- --"
#             # if bindings[:object].try(:en_file) && bindings[:object].try(:en_file).exists?
# #               bindings[:view].link_to bindings[:object].en_file.url, target: "_blank" do
# #                 bindings[:view].content_tag(:i, "", class: "icon-file") + " #{I18n.t('actions.download')}"
# #               end
# #             else
# #               "-- --"
# #             end
#           end
#         end
#         field :ja_file do
#           pretty_value do
#             "-- --"
#             # if bindings[:object].try(:ja_file) && bindings[:object].try(:ja_file).exists?
# #               bindings[:view].link_to bindings[:object].ja_file.url, target: "_blank" do
# #                 bindings[:view].content_tag(:i, "", class: "icon-file") + " #{I18n.t('actions.download')}"
# #               end
# #             else
# #               "-- --"
# #             end
#           end
#         end
        field :active_flag do
          pretty_value do
            if bindings[:object].active_flag == Manual::ACTIVE
              bindings[:view].content_tag(:i, "", class: "icon-check")
            else
              bindings[:view].content_tag(:i, "", class: "icon-stop")
            end
          end
        end
      end

      show do
        exclude_fields :updated_at, :created_at, :en_file_file_name, :en_file_content_type, :en_file_file_size, :ja_file_file_name, :ja_file_content_type, :ja_file_file_size

        field :version
        # field :en_file do
#           "-- --"
#           # pretty_value do
# #             if bindings[:object].try(:en_file)
# #               bindings[:view].link_to bindings[:object].en_file.url, target: "_blank" do
# #                 bindings[:view].content_tag(:i, "", class: "icon-file") + " #{I18n.t('actions.download')}"
# #               end
# #             else
# #               "-- --"
# #             end
# #           end
#         end
#         field :ja_file do
#           "-- --"
#           # pretty_value do
# #             if bindings[:object].try(:ja_file)
# #               bindings[:view].link_to bindings[:object].ja_file.url, target: "_blank" do
# #                 bindings[:view].content_tag(:i, "", class: "icon-file") + " #{I18n.t('actions.download')}"
# #               end
# #             else
# #               "-- --"
# #             end
# #           end
#         end
        field :active_flag do
          pretty_value do
            if bindings[:object].active_flag == Manual::ACTIVE
              bindings[:view].content_tag(:i, "", class: "icon-check") + " #{I18n.t('labels.active')}"
            else
              bindings[:view].content_tag(:i, "", class: "icon-stop") + " #{I18n.t('labels.inactive')}"
            end
          end
        end
      end
    end
  end
end