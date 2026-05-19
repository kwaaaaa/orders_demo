Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    resources :users, only: %i[index show]
    resources :orders, only: [] do
      member do
        post :transition
      end
    end
  end
end
