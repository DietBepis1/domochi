class Organization < ApplicationRecord
  has_many :properties, dependent: :destroy
  has_many :lease_templates, dependent: :destroy
  has_many :users, dependent: :nullify
end
