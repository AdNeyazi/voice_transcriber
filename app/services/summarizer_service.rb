class SummarizerService
  def initialize(text)
    @text = text
  end

  def summarize
    return "" if @text.blank?

    api_key = ENV["OPENAI_API_KEY"]
    content = nil
    if api_key.present?
      system_prompt = "You are a concise summarizer. Provide a short summary (3-5 lines) and a 1-sentence TL;DR."
      user_prompt = "Summarize the following conversation:\n\n#{@text}"

      begin
        resp = HTTParty.post(
          "https://api.openai.com/v1/chat/completions",
          headers: {
            "Authorization" => "Bearer #{api_key}",
            "Content-Type" => "application/json"
          },
          body: {
            model: "gpt-4o-mini",
            messages: [
              { role: "system", content: system_prompt },
              { role: "user", content: user_prompt }
            ],
            max_tokens: 300
          }.to_json,
          timeout: 20
        )
        body = JSON.parse(resp.body) rescue {}
        content = body.dig("choices", 0, "message", "content")
      rescue => _e
        content = nil
      end
    end

    return content if content.present?
    fallback_summarize(@text)
  end

  private

  def fallback_summarize(text)
    sentences = text.to_s.strip.split(/(?<=[\.!?])\s+/)
    main = sentences.first(3).join(" ")
    tldr = sentences.first.to_s.strip
    tldr = tldr.length > 140 ? tldr[0, 137] + "..." : tldr
    "Summary: #{main}\n\nTL;DR: #{tldr}"
  end
end
