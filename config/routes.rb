require "sidekiq/web"

Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Sidekiq dashboard. Mounted in development only; gate behind auth before
  # exposing in production.
  mount Sidekiq::Web => "/sidekiq" if Rails.env.development?

  resources :campaigns, only: %i[ index create show destroy ] do
    resource :dispatch, only: :create, module: :campaigns
    resource :progress, only: :show, module: :campaigns
    resource :schedule, only: %i[ create destroy ], module: :campaigns
    resource :reset, only: :create, module: :campaigns
  end
  root "campaigns#index"

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
