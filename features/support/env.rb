require 'simplecov'
require 'webmock/cucumber'
require 'cucumber/rails'

WebMock.disable_net_connect!(allow_localhost: true)
SimpleCov.start 'rails'
ActionController::Base.allow_rescue = false

begin
  DatabaseCleaner.strategy = :transaction
rescue NameError
  raise "You need to add database_cleaner to your Gemfile (in the :test group) if you wish to use it."
end

Cucumber::Rails::Database.javascript_strategy = :truncation

Capybara.register_driver :selenium do |app|
  Capybara::Selenium::Driver.new(app, browser: :chrome)
end

Capybara.register_driver :selenium_chrome_headless do |app|
  options = Selenium::WebDriver::Chrome::Options.new

  # Headless mode options
  options.add_argument('--headless')  # Run without GUI
  options.add_argument('--no-sandbox')
  options.add_argument('--disable-dev-shm-usage')
  options.add_argument('--window-size=1920,1080')

  # Optional performance and security settings
  options.add_argument('--disable-gpu')
  options.add_argument('--remote-debugging-port=9222')
end

Capybara.default_driver = :selenium_chrome
Capybara.javascript_driver = :selenium_chrome
