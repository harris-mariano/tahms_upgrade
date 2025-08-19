class CreateBranches < ActiveRecord::Migration
  def change
    create_table :branches do |t|
      t.string :name, null: false
      t.string :game_order
      t.string :sub_category_order

      t.timestamps null: false
    end
  end
end
