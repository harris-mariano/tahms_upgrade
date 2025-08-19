class AddColumnEnFileDataAndJaFileDataToManual < ActiveRecord::Migration
  def change
    add_column :manuals, :en_file_data, :longblob
    add_column :manuals, :ja_file_data, :longblob
  end
end
