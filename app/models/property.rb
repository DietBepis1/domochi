class Property < ApplicationRecord
  belongs_to :organization

  has_many :tasks, dependent: :destroy
  has_many :leases, dependent: :restrict_with_error
end
