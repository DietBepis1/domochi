FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password123" }
    first_name { "Pat" }
    role { "tenant" }

    trait :with_organization do
      organization
    end
  end
end
