class AddAttachmentEnFileJaFileToManuals < ActiveRecord::Migration
  def self.up
    change_table :manuals do |t|
      t.attachment :en_file
      t.attachment :ja_file
    end
  end

  def self.down
    remove_attachment :manuals, :en_file
    remove_attachment :manuals, :ja_file
  end
end
