require "database_cleaner/active_record"

RSpec.configure do |config|
  config.before(:suite) do
    DatabaseCleaner.clean_with(:truncation)
  end

  # Fast transaction rollback for most specs...
  config.before(:each) do
    DatabaseCleaner.strategy = :transaction
  end

  # ...but JS/system specs run the app in a separate thread/connection and rely
  # on after_commit callbacks (Turbo broadcasts), so they need committed data.
  config.before(:each, type: :system, js: true) do
    DatabaseCleaner.strategy = :truncation
  end

  # Runs after the strategy is chosen above (definition order), so start picks
  # up the right strategy.
  config.before(:each) do
    DatabaseCleaner.start
  end

  config.append_after(:each) do
    DatabaseCleaner.clean
  end
end
