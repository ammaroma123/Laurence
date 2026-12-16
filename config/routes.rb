Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token

  root "home#index"

  resources :items do
    get :lookup, on: :collection
    resources :item_costs, only: %i[create destroy], path: "costs"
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
    delete "documents/:document_id", action: :remove_document, on: :member, as: :remove_document
  end
  resources :purchases, only: %i[index new create show]
  resources :sales, only: %i[index new create show] do
    get :item_row, on: :collection
    member do
      post :cancel
      get :invoice
    end
    resources :payments, only: :create do
      post :confirm, on: :member
      post :reopen, on: :member
    end
    resources :sale_returns, only: %i[new create], path: "returns"
  end
  resources :sale_returns, only: %i[index show], path: "returns"
  resources :expense_categories, only: %i[index create destroy], path: "expenses/categories"
  resources :expenses, except: :show
  get "reports/sales", to: "reports#sales", as: :sales_report
  resources :users, only: %i[index new create edit update]
  resource :settings, only: :edit
  resource :display_currency, only: :update
  resources :stores, path: "shops", only: %i[index new create edit update] do
    post :switch, on: :member
    resources :code_series, only: :create
  end
  resources :branches, only: %i[show create] do
    resources :holders, only: %i[create]
  end
  resources :holders, only: %i[show edit update]
  get "stores", to: "branches#index", as: :stock_where

  get "up" => "rails/health#show", as: :rails_health_check
end
