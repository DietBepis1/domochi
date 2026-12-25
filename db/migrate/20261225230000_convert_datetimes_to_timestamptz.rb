# Converts every existing datetime column to timestamptz, to match
# config/initializers/postgres_timestamptz.rb. Rails wrote all existing values in UTC,
# so they're read as UTC during the conversion. On a fresh database the columns are
# already timestamptz and this is a no-op. precision: 6 matches what t.datetime creates
# (change_column would otherwise drop it).
class ConvertDatetimesToTimestamptz < ActiveRecord::Migration[8.1]
  COLUMNS = {
    users: %i[created_at updated_at],
    sessions: %i[created_at updated_at],
    organizations: %i[created_at updated_at],
    properties: %i[created_at updated_at],
    tasks: %i[completed_at created_at updated_at],
    templates: %i[created_at updated_at],
    leases: %i[executed_at ended_at created_at updated_at],
    lease_amendments: %i[executed_at created_at updated_at],
    lease_term_versions: %i[created_at updated_at]
  }.freeze

  def up
    # :datetime is timestamptz via the initializer. (Rails ignores precision for :timestamptz.)
    each_column do |table, column|
      change_column table, column, :datetime, precision: 6, using: "#{column} AT TIME ZONE 'UTC'"
    end
  end

  def down
    # :datetime now means timestamptz, so name the old type explicitly.
    each_column do |table, column|
      change_column table, column, :timestamp, precision: 6, using: "#{column} AT TIME ZONE 'UTC'"
    end
  end

  private

  def each_column
    COLUMNS.each do |table, columns|
      columns.each { |column| yield table, column }
    end
  end
end
