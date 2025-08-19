class RemoveGameOrderAndSubCategoryOrderFromBranch < ActiveRecord::Migration
  def change
    remove_column :branches, :game_order, :string
    remove_column :branches, :sub_category_order, :string
  end
end
