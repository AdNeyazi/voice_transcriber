Rails.application.routes.draw do
  root "transcriptions#new"
  get "/transcribe", to: "transcriptions#new", as: :transcribe
  get "/summary/:id", to: "transcriptions#summary", as: :summary
  resources :transcriptions, only: [ :new, :create, :show ] do
    member do
      get "summary"
    end
  end
end
