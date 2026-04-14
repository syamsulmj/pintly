Rails.application.routes.draw do
  # Login & Signup
  get "login", to: "sessions#login"
  post "login", to: "sessions#authenticate"

  get "signup", to: "sessions#signup"
  post "signup", to: "sessions#register"

  delete "logout", to: "sessions#logout"

  # Shortened URL paths
  resources :shortened_urls, only: [ :show, :new, :create, :destroy, :edit, :update ]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"

  get ":short_code", to: "redirects#show"
end
