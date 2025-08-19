class CreateMainCategories < ActiveRecord::Migration
  def change
    create_table :main_categories do |t|
      t.string :en_name
      t.string :ja_name
    end
  end
end
