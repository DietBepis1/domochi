FactoryBot.define do
  factory :lease do
    property
    template { association :template, organization: property.organization }

    trait :with_terms do
      after(:create) { |lease| create(:lease_term_version, lease:) }
    end
  end
end
