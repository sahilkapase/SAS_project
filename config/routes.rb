Rails.application.routes.draw do

  devise_for :users ,  :controllers => { :registrations => 'registrations'}
  devise_scope :user do
    get '/users/sign_out' => 'devise/sessions#destroy'
    post '/users/upgrade_plan', to: 'users#upgrade_plan'
  end
  root "welcome#index"
  
  # Static pages
  get '/pricing', to: 'pages#pricing', as: 'pricing'
  
  # Images routes for project gallery
  resources :images
  resources :projects do
    resources :artifacts, only: [:create, :destroy]
    resources :project_invitations, only: [:index, :new, :create, :destroy], path: 'invitations'
  end
  
  # Token-based invitation routes (not nested)
  scope :invitations do
    get ':token/accept', to: 'project_invitations#show_accept', as: 'show_accept_project_invitation'
    post ':token/accept', to: 'project_invitations#accept', as: 'accept_project_invitation'
    post ':token/reject', to: 'project_invitations#reject', as: 'reject_project_invitation'
  end
  
  resources :members, only: [:new, :create]
  
  resources :invitations, only: [:index] do
    member do
      put :accept
    end
  end
  
  # Token-based organization invitation routes
  scope :org_invitations do
    get ':token/accept', to: 'invitations#show_accept', as: 'show_accept_org_invitation'
    post ':token/accept', to: 'invitations#accept_token', as: 'accept_org_invitation'
  end
  
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
