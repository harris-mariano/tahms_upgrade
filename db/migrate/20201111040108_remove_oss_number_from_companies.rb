class RemoveOssNumberFromCompanies < ActiveRecord::Migration
  def change
    remove_column :companies, :oss_number, :string
  end
end
