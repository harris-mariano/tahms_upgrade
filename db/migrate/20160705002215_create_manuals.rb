class CreateManuals < ActiveRecord::Migration
  def change
    create_table :manuals do |t|
      t.string :version
      
      t.timestamps null: false
    end
  end
end
