FactoryBot.define do
  factory :template do
    organization
    sequence(:name) { |n| "Template #{n}" }
    kind { "lease" }

    trait :amendment do
      kind { "amendment" }
    end
  end
end
