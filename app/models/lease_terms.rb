# Loads the versioned JSON Schemas that LeaseTermVersion#terms are validated against
# (app/schemas/lease_terms/v<N>.json).
module LeaseTerms
  CURRENT_SCHEMA_VERSION = 1
  SCHEMA_DIR = Rails.root.join("app/schemas/lease_terms")

  # The JSON schema for a version, or nil if there is no such version.
  def self.schema(version)
    return unless version.is_a?(Integer)

    @schemas ||= {}
    @schemas.fetch(version) do
      path = SCHEMA_DIR.join("v#{version}.json")
      @schemas[version] = path.exist? ? JSONSchemer.schema(path) : nil
    end
  end
end
