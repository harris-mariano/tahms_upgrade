class BranchSubCategory < ApplicationRecord
  belongs_to :sub_category
  belongs_to :branch
end
