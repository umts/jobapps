# frozen_string_literal: true

Rails.application.routes.draw do
  root 'positions#apply'

  mount MaintenanceTasks::Engine, at: '/maintenance_tasks'

  resources :positions do
    resources :submissions, only: %i[index new create show], shallow: true
    member do
      get :saved_applications
    end
  end

  get '/up' => 'rails/health#show', as: :rails_health_check

  resources :users, only: :index
end
