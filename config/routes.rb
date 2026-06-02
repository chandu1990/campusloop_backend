Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  mount ActionCable.server => "/cable"
  mount Sidekiq::Web => "/sidekiq"

  namespace :api do
    namespace :v1 do
      scope :auth do
        post "register", to: "auth#register"
        post "login", to: "auth#login"
        post "confirm_email", to: "auth#confirm_email"
        post "resend_confirmation", to: "auth#resend_confirmation"
        post "set_password", to: "auth#set_password"
        get "me", to: "auth#me"
        delete "logout", to: "auth#logout"
      end

      get "tenants/:slug", to: "tenants#show"
      get "tenants/:slug/branding", to: "tenants#branding"
      patch "tenant", to: "tenants#update"

      resources :users, only: %i[index show update] do
        member do
          post :graduate
        end
      end
      resources :branches, only: %i[index create update]

      resources :posts do
        member do
          post :like
          delete :unlike
          post :share
        end
        resources :comments, only: %i[index create destroy]
      end

      resources :events do
        member do
          post :rsvp
          get :rsvps
        end
      end

      resources :chats, only: %i[index show create destroy] do
        member do
          delete :clear
          get :messages
          post :messages, action: :create_message
        end
      end

      resources :chat_requests, only: %i[index] do
        member do
          patch :accept
          patch :decline
        end
      end

      resources :notifications, only: %i[index] do
        collection do
          post :mark_all_read
        end
        member do
          patch :mark_read
        end
      end

      resources :reports, only: %i[create]

      post "uploads", to: "uploads#create"

      get "admin/dashboard", to: "admin#dashboard"
      get "admin/reports", to: "admin#reports"
      patch "admin/reports/:id", to: "admin#update_report"
      patch "admin/posts/:id/moderate", to: "admin#moderate_post"

      namespace :admin do
        resources :users, only: %i[index create update destroy] do
          collection do
            post :bulk, action: :bulk_create
          end
        end
      end
    end
  end
end
