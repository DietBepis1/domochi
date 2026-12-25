# Make t.datetime and t.timestamps create `timestamp with time zone` (timestamptz) columns
# rather than Postgres's `timestamp without time zone`. timestamptz stores an unambiguous
# instant (normalized to UTC), so values stay correct even when written outside Rails,
# e.g. raw SQL using now() from a session in another time zone.
ActiveSupport.on_load(:active_record_postgresqladapter) do
  self.datetime_type = :timestamptz
end
