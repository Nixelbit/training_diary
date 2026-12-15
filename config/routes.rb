Rails.application.routes.draw do
  root "workouts#index"

  get "sign_in", to: "sessions#new", as: :sign_in
  post "sign_in", to: "sessions#create"
  delete "sign_out", to: "sessions#destroy", as: :sign_out

  resources :passwords, param: :token

  get "sign_up", to: "registrations#new", as: :sign_up
  post "sign_up", to: "registrations#create"

  resources :workouts do
    resources :workout_exercises, only: [ :index, :new, :create ] do
      resources :exercise_sets, only: [ :index, :new, :create ]
    end
  end

  resources :workout_exercises, only: [ :show, :edit, :update, :destroy ]
  resources :exercise_sets, only: [ :show, :edit, :update, :destroy ]

  resources :exercises
end
