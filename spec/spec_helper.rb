require 'webmock/rspec'
require 'simplecov'
require 'simplecov-rspec'

SimpleCov::RSpec.start(
  coverage_threshold: 90,
  fail_on_low_coverage: true,
  list_uncovered_lines: false
)

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
  config.profile_examples = 10
  config.order = :random
  Kernel.srand config.seed
end
