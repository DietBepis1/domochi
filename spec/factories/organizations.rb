FactoryBot.define do
  factory :organization do
    sequence(:name) { |n| "Organization #{n}" }
    address_line_1 { "100 Market Street" }
    city { "Springfield" }
    region { "IL" }
    country { "US" }
    postal_code { "62701" }
  end
end
