Rails.application.routes.draw do
  devise_for :users
  resources :blogs

  get 'home', to: 'pages#home'
  get 'about', to: 'pages#about'
  get 'resume', to: 'pages#resume'
  get "/:wedding", to: "wedding#show",
    constraints: ->(request) { !request.path_info.match?(%r{\A/topics(?:[./]|\z)}) }

  root to: 'pages#home'
end
