class TranscriptionsController < ApplicationController
  skip_forgery_protection only: [ :create ]

  def new
    @transcription = Transcription.new
  end

  def create
    @transcription = Transcription.create!(status: "pending")
    if params[:audio]
      @transcription.audio.attach(params[:audio])
    end


    client_text = params[:raw_text].to_s
    @transcription.update(raw_text: client_text) if client_text.present?
    if @transcription.audio.attached?
      begin
        raw_text = SpeechToTextService.new(@transcription.audio).transcribe
        # Preserve existing text if STT returns empty
        final_text = raw_text.present? ? raw_text : @transcription.raw_text.to_s
        @transcription.update(raw_text: final_text, status: "processed")
      rescue => e
        @transcription.update(status: "failed")
      end
    end
    # If no audio, but client provided text, mark as processed
    if !@transcription.audio.attached? && client_text.present?
      @transcription.update(status: "processed")
    end
    render json: { id: @transcription.id }, status: :created
  end

  def show
    @transcription = Transcription.find(params[:id])
    render json: { id: @transcription.id, raw_text: @transcription.raw_text, summary: @transcription.summary }
  end

  def summary
    @transcription = Transcription.find(params[:id])
    @transcription.update(status: "summarizing")
    summary = SummarizerService.new(@transcription.raw_text).summarize
    @transcription.update(summary: summary, status: "processed")
    render json: { summary: summary }
  rescue => e
    @transcription&.update(status: "failed")
    render json: { error: e.message }, status: 500
  end
end
