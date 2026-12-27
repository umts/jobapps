# frozen_string_literal: true

source 'https://rubygems.org'
ruby '4.0.10'

gem 'action_policy'
gem 'bootsnap', require: false
gem 'cssbundling-rails'
gem 'csv'
gem 'friendly_id'
gem 'haml'
gem 'haml-rails'
gem 'icalendar'
gem 'irb'
gem 'jbuilder'
gem 'jsbundling-rails'
gem 'kaminari'
gem 'maintenance_tasks'
gem 'prawn'
gem 'prawn-table'
gem 'propshaft'
gem 'puma'
gem 'rails', '~> 8.1.3'
gem 'redcarpet'
gem 'stimulus-rails'
gem 'thruster', require: false
gem 'trilogy'
gem 'umts-auth', '0.0.0.pre.dev', github: 'umts/auth', branch: 'main'
gem 'umts-brand', '0.0.0.pre.dev', github: 'umts/brand', branch: 'main'

group :production do
  gem 'exception_notification'
  gem 'solid_queue'
end

group :development do
  gem 'bcrypt_pbkdf', require: false
  gem 'brakeman', require: false
  gem 'capistrano', require: false
  gem 'capistrano-bundler', require: false
  gem 'capistrano-passenger', require: false
  gem 'capistrano-pending', require: false
  gem 'capistrano-rails', require: false
  gem 'ed25519', require: false
  gem 'listen'
  gem 'overcommit', require: false
  gem 'rubocop', require: false
  gem 'rubocop-capybara', require: false
  gem 'rubocop-factory_bot', require: false
  gem 'rubocop-performance', require: false
  gem 'rubocop-rails', require: false
  gem 'rubocop-rake', require: false
  gem 'rubocop-rspec', require: false
  gem 'rubocop-rspec_rails', require: false
end

group :development, :test do
  gem 'better_errors', require: false
  gem 'binding_of_caller', require: false
  gem 'debug'
  gem 'dotenv'
  gem 'factory_bot_rails'
  gem 'faker'
  gem 'haml_lint'
  gem 'rspec-rails'
end

group :test do
  gem 'capybara'
  gem 'selenium-webdriver'
  gem 'shoulda-matchers'
  gem 'simplecov'
end
