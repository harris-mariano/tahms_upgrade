class CreateHumanCosts < ActiveRecord::Migration
  def change
    create_table :human_costs do |t|
      t.string :month
      t.integer :year
      t.integer :branch_id
      t.decimal :cost

      t.timestamps null: false
    end
  end
end
