class BranchGame < ApplicationRecord
  belongs_to :game
  belongs_to :branch
end
