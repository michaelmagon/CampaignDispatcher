require_relative "boot"

# Apple Silicon (arm64) Macs running an x86_64 Ruby under Rosetta 2 get the
# x86_64 Tailwind v4 binary from tailwindcss-ruby, which crashes with SIGILL.
# On such a host, point the gem at the native arm64 binary vendored in
# vendor/tailwindcss/. Guarded so Linux deploys/CI fall back to the gem's own
# platform binary.
if RUBY_PLATFORM.include?("darwin")
  _tailwind_dir = File.expand_path("../vendor/tailwindcss", __dir__)
  ENV["TAILWINDCSS_INSTALL_DIR"] ||= _tailwind_dir if File.exist?(File.join(_tailwind_dir, "tailwindcss"))
end

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
# require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module CampaignDispatcher
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 7.1

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w(assets tasks))

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.time_zone = "Central Time (US & Canada)"
    # config.eager_load_paths << Rails.root.join("extras")

    # Don't generate system test files.
    config.generators.system_tests = nil

    # Use Sidekiq to process Active Job background jobs.
    config.active_job.queue_adapter = :sidekiq
  end
end
