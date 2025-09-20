# Voice Transcriber

Record voice in the browser, see live transcription, then view full transcription and a summary.

## Setup

```bash
bundle install
bin/rails db:prepare
```

Versions:

- Ruby: 3.3.4 (see `.ruby-version`)
- Rails: ~> 8.0.2 (see `Gemfile`)

Environment (optional but recommended):

```
OPENAI_API_KEY=your_openai_key
```

Start server:

```bash
bin/rails s
```

Visit: `http://localhost:3000/transcribe`

## Usage

- Click Start Listening, allow mic, speak, then Stop.
- Live text shows if your browser supports Web Speech API (Chrome/Edge recommended).
- Final transcription and summary appear after upload.

## Endpoints

- `GET /transcribe` — UI page
- `POST /transcriptions` — accepts `audio` and optional `raw_text`; returns `{ id }`
- `GET /transcriptions/:id` — `{ id, raw_text, summary }`
- `GET /transcriptions/:id/summary` and `GET /summary/:id` — `{ summary }`

## Notes

- STT: OpenAI Whisper (`whisper-1`).
- Summary: OpenAI Chat Completions (`gpt-4o-mini`) with local fallback.

## Testing

```bash
bundle exec rspec
```
