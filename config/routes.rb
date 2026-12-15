Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  root "home#index"

  resources :items do
    get :lookup, on: :collection
    member do
      post :move
      post :send_out
      post :bring_back
    end
  end
  resources :movements, only: :index
  resources :count_sheets, only: %i[index show create update] do
    member do
      post :close
      post :owner_check
    end
  end
  resources :tray_cards, only: %i[index show], param: :location
  resources :suppliers, only: %i[index show]
  resources :customers do
    get :lookup, on: :collection
  end
  resources :purchases, only: %i[index new create show]
  resources :sales, only: %i[index new create show] do
    post :cancel, on: :member
    resources :payments, only: :create
  end
  resources :users, only: %i[index new create edit update]
  resource :settings, only: %i[edit update]

  get "up" => "rails/health#show", as: :rails_health_check
end
