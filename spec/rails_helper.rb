ENV["RAILS_ENV"] ||= "test"

env_test = File.expand_path("../.env.test", __dir__)
if File.exist?(env_test)
  require "dotenv"
  Dotenv.load(env_test)
end

require_relative "../config/environment"
abort("The Rails environment is running in production mode!") if Rails.env.production?
require "rspec/rails"

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.before do
    ActiveJob::Base.queue_adapter = :test
  end

  config.before(:each, type: :request) do
    host! "www.example.com"
  end
end
