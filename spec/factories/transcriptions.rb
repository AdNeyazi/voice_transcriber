FactoryBot.define do
  factory :transcription do
    raw_text { "Hello world" }
    summary { "Short summary" }
    status { "pending" }
  end
end
