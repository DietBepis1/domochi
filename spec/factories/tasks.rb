FactoryBot.define do
  factory :task do
    property
    kind { "maintenance" }
    details { "Fix the leaking kitchen faucet" }

    trait :completed do
      completed_at { Time.current }
    end
  end
end
