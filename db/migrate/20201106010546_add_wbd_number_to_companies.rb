class AddWbdNumberToCompanies < ActiveRecord::Migration
  def change
    add_column :companies, :wbd_number, :string
  end
end
