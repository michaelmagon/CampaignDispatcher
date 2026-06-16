require "capybara/rspec"
require "selenium/webdriver"

# Broadcasts arrive asynchronously over Action Cable; give them room to land.
Capybara.default_max_wait_time = 15

# Headless Chrome for JavaScript-driven system specs (Turbo Streams/Frames,
# Action Cable). Selenium 4 manages the driver binary automatically.
Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--no-sandbox")
  options.add_argument("--disable-gpu")
  options.add_argument("--disable-dev-shm-usage")
  options.add_argument("--window-size=1400,1400")

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

RSpec.configure do |config|
  # Fast, JS-less driver by default.
  config.before(:each, type: :system) do
    driven_by :rack_test
  end

  # Opt in to a real browser per example with `js: true`.
  config.before(:each, type: :system, js: true) do
    driven_by :headless_chrome
  end
end
