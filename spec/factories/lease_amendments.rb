FactoryBot.define do
  factory :lease_amendment do
    lease
    template { association :template, :amendment, organization: lease.property.organization }
    effective_on { Date.new(2026, 7, 1) }

    trait :termination do
      kind { "termination" }
    end

    trait :executed do
      status { "executed" }
      executed_at { Time.current }
    end
  end
end
