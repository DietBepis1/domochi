FactoryBot.define do
  factory :lease_term_version do
    lease
    schema_version { LeaseTerms::CURRENT_SCHEMA_VERSION }
    start_date { Date.new(2026, 1, 1) }
    end_date { Date.new(2026, 12, 31) }
    effective_range { start_date.. }
    terms do
      {
        currency: "USD",
        rent_cents: 150_000,
        rent_due_day: 1,
        deposit_cents: 150_000
      }
    end
  end
end
