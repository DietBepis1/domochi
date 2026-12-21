class Organization < ApplicationRecord
  has_many :properties, dependent: :destroy
end
