FactoryBot.define do
  factory :lease_template do
    organization
    sequence(:name) { |n| "Lease template #{n}" }
  end
end
