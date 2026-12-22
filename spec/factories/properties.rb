FactoryBot.define do
  factory :property do
    organization
    sequence(:address_line_1) { |n| "#{n} Main Street" }
    address_line_2 { "" }
    city { "Springfield" }
    region { "IL" }
    country { "US" }
    postal_code { "62701" }
    data { {} }
  end
end
