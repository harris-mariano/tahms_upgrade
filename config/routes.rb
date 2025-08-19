Rails.application.routes.draw do
  root :to => 'main#new'

  mount RailsAdmin::Engine => '/admin', as: 'rails_admin'
  mount TeamBanana::Engine => "/team_banana"

  devise_for :users, controllers: { registrations: 'registrations', sessions: 'session/sessions' }

  resources :user_task_logs, only: [:index, :update, :destroy]
  resources :main, only: [:new]
  resources :manuals, only: [:show]
  resources :work_statuses, only: [:index]

  resources :profiles, only: [] do
    collection do
      get :wiki
      get :settings
    end
  end

  resource :timezones, only: :update

  resource :locales, only: :update

  resources :public_actions, only: [:index] do
    collection do
      get :server_time
      put :change_locale
    end
  end

  namespace :api do
    resources :user_work_logs do
      collection { get :current }
      member { post :end_work }
    end

    resources :user_task_logs do
      collection { get :current }
      member { post :end_task }
    end
  end

  get "/about/*page" => "about#show", constraints: { page: /.*/ }, as: :about_version

  match ':not_found' => 'main#new', via: :get, :constraints => { :not_found => /.*/ }
end
