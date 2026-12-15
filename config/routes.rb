Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  root "home#index"

  resources :watches do
    get :lookup, on: :collection
  end
  resources :customers do
    get :lookup, on: :collection
  end
  resources :purchases, only: %i[index new create show]
  resources :sales, only: %i[index new create show] do
    post :cancel, on: :member
    resources :payments, only: :create
  end
  resources :users, only: %i[index new create edit update]

  get "up" => "rails/health#show", as: :rails_health_check
end
