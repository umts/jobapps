# frozen_string_literal: true

Rails.application.routes.draw do
  root 'positions#apply'

  mount MaintenanceTasks::Engine, at: '/maintenance_tasks'

  resources :positions do
    member do
      get :saved_applications
    end
    resource :draft, only: %i[show update destroy], controller: :position_drafts do
      post :publish
    end
  end

  get '/up' => 'rails/health#show', as: :rails_health_check

  resources :users, only: :index
end
