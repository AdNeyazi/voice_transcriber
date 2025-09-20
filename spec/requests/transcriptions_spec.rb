require 'rails_helper'

RSpec.describe "Transcriptions", type: :request do
  describe "GET /transcriptions/:id/summary" do
    let!(:transcription) { Transcription.create!(raw_text: "Hello there", status: "processed") }

    it "returns summarized text" do
      allow_any_instance_of(SummarizerService).to receive(:summarize).and_return("Short summary")

      get "/transcriptions/#{transcription.id}/summary"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["summary"]).to eq("Short summary")
      expect(Transcription.find(transcription.id).summary).to eq("Short summary")
    end
  end

  describe "GET /summary/:id" do
    let!(:transcription) { Transcription.create!(raw_text: "Hello there", status: "processed") }

    it "returns summarized text via top-level route" do
      allow_any_instance_of(SummarizerService).to receive(:summarize).and_return("Short summary 2")

      get "/summary/#{transcription.id}"

      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["summary"]).to eq("Short summary 2")
    end
  end
end
