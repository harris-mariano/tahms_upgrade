class CreateSubCategories < ActiveRecord::Migration
  def change
    create_table :sub_categories do |t|
      t.string :en_name
      t.string :ja_name

      t.integer :main_category_id
    end
  end
end
