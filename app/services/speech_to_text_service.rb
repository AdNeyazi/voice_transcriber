class SpeechToTextService
  def initialize(active_storage_attachment)
    @attachment = active_storage_attachment
  end

  def transcribe
    file = Tempfile.new([ "audio", File.extname(@attachment.filename.to_s) ])
    file.binmode
    file.write(@attachment.download)
    file.rewind

    api_key = ENV["OPENAI_API_KEY"]
    raise "Missing OPENAI_API_KEY" if api_key.blank?

    require "faraday"
    require "faraday/multipart"
    conn = Faraday.new(url: "https://api.openai.com") do |f|
      f.request :multipart
      f.request :url_encoded
      f.adapter Faraday.default_adapter
    end
    payload = {
      model: "whisper-1",
      file: Faraday::Multipart::FilePart.new(file.path, "audio/webm", @attachment.filename.to_s)
    }
    resp = conn.post("/v1/audio/transcriptions", payload) do |req|
      req.headers["Authorization"] = "Bearer #{api_key}"
    end
    body = JSON.parse(resp.body) rescue {}
    body["text"].to_s
  ensure
    file.close
    file.unlink
  end
end
