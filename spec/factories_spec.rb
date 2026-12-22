require "rails_helper"

# Builds every factory and trait and checks that each one is valid.
RSpec.describe "Factories" do
  it "are all valid" do
    FactoryBot.lint traits: true
  end
end
