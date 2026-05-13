Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  
  root 'home#index'

  match "search_group_pattern" => "group_patterns#index",  :via => [:get, :post]
  match "search_products" => "products#index",  :via => [:get, :post]

  match "generate_keywords" => "keyword_lists#index",  :via => [:get, :post]
  get  "/register", to: "users#new",    as: :register
  post "/users",    to: "users#create", as: :users
#GET /horn_reports

get    'login',  to: 'sessions#new'
post   'login',  to: 'sessions#create'
delete 'logout', to: 'sessions#destroy'
get 'horn_reports', to: 'horn_reports#index'
  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resources :posts, only: [:create] do
    resources :comments, only: [:create]
  end
  resources :m_order_on_wins do
    member do 
      get :next_process_state
      get :new_note   # Route để hiển thị form: GET /orders/1/new_note
      post :create_note # Route để lưu ghi chú: POST /orders/1/create_note
    end
  end
  resources :keyword_lists do

  end
  resources :packings do
    member do
      get :re_pack
      get :finish_state
    end
  end
  resources :stock_in_documents do
    member do
      get :approve
    end
  end
  resources :stock_out_documents do
    member do
      get :approve
    end
  end
  resources :epack_orders do
    collection do
      post :import
    end
    member do
      
      get 'next'
      get 'previous'
    end
  end
  resources :prints do
    collection do
      post :order
      post :epack_order
      post :horn_inventory
      get :print_choduyet
      get :customs_label
      get :haiquan_label
      get :vandon_label
    end
  end
  resources :adjustments do
    member do
      get 'update_quantity'
    end
  end
  resources :daily_products do
    
  end
  namespace :products do
    resource :lookup, only: [:show], controller: :lookup  
  end
  namespace :horn_products do
    resource :lookup, only: [:show], controller: :lookup  
  end
  resources :horn_products do
    member do
      put 'quick_update'
      get 'clone'

    end
    collection do
      post :import
    end
  end
  resources :publics do
    collection do
      get :public_slideshow
      post 'add_comment'
      
    end
  end
  resources :group_patterns
 resources :users do
    member do 
      get :assign_to
    end
  end
  resources :products do
    member do
      put 'quick_update'
      get 'clone'

    end
    collection do
      get :needs_follow
      get :export_restock_list
       get :inventory
  
    
  
    end

  end
resources :horn_orders do
    collection do
      get :update_horn_product_state
      get :create_packing
      get :pack_shipping_fee
    end
    member do
      get :update_tracking  
      get 'huy'
    
      get 'clone'
      get 'next_state'
      get 'previous_state'
      get 'finish_state'
      get 'create_epack'
      get :pack
    end
  end
  resources :orders do
    collection do
      get :update_product_state
      get :create_packing
    end
    member do
      get :update_tracking  
      get 'huy'
      post :create_task
      get 'pay_money'
      get 'clone'
      get 'next_state'
      get 'previous_state'
      get 'create_epack'
      get :pack
    end
  end

  #resources :reports do
  #  collection do
  #    get :order_list
  #  end
  

  #end
  resource :report, only: [:show]



  # Defines the root path route ("/")
  # root "posts#index"
end
