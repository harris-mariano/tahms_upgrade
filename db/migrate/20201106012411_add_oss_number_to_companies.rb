class AddOssNumberToCompanies < ActiveRecord::Migration
  def change
    add_column :companies, :oss_number, :string
  end
end
