class RenameColumns < ActiveRecord::Migration
  def self.up
    rename_column :manuals, :en_file_file_name, :en_filename
    rename_column :manuals, :en_file_content_type, :en_content_type
    rename_column :manuals, :en_file_file_size, :en_file_size

    rename_column :manuals, :ja_file_file_name, :ja_filename
    rename_column :manuals, :ja_file_content_type, :ja_content_type
    rename_column :manuals, :ja_file_file_size, :ja_file_size
  end

  def self.down
    rename_column :manuals, :en_filename, :en_file_file_name
    rename_column :manuals, :en_content_type, :en_file_content_type
    rename_column :manuals, :en_file_size, :en_file_file_size

    rename_column :manuals, :ja_filename, :ja_file_file_name
    rename_column :manuals, :ja_content_type, :ja_file_content_type
    rename_column :manuals, :ja_file_size, :ja_file_file_size
  end
end
