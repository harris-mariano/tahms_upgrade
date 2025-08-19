class CreateBranchSubCategories < ActiveRecord::Migration
  def change
    create_table :branch_sub_categories do |t|
      t.column :branch_id, :integer
      t.column :sub_category_id, :integer
      t.column :position, :integer
      t.timestamps null: false
    end
  end
end
