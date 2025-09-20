import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="transcribe"
export default class extends Controller {
  static targets = ["status", "live", "final"]

  connect() {
    this.mediaRecorder = null
    this.chunks = []
    this.liveText = ''
    this.recognition = null
    this.isRecording = false
    this.startButton = null
    this.stopButton = null
  }

  async start() {
    try {
      // request microphone access
      this.stream = await navigator.mediaDevices.getUserMedia({ audio: true })

      // record audio with MediaRecorder
      this.mediaRecorder = new MediaRecorder(this.stream)
      this.chunks = []
      this.mediaRecorder.ondataavailable = e => this.chunks.push(e.data)
      this.mediaRecorder.start()

      // real-time transcription with Web Speech API
      const SpeechRecognitionCtor = window.SpeechRecognition || window.webkitSpeechRecognition
      if (!SpeechRecognitionCtor) {
        this.statusTarget.textContent = '❌ Live transcription (Web Speech API) not supported in this browser.'
      } else {
        this.recognition = new SpeechRecognitionCtor()
        this.recognition.interimResults = true
        this.recognition.continuous = true
        this.recognition.lang = 'en-US'

        this.recognition.onresult = (event) => {
          let interim = ''
          let final = ''
          for (let i = event.resultIndex; i < event.results.length; ++i) {
            const res = event.results[i]
            if (res.isFinal) final += res[0].transcript
            else interim += res[0].transcript
          }
          this.liveText += final
          this.liveTarget.textContent = this.liveText + interim
        }

        this.recognition.onerror = (e) => {
          console.error(e)
          this.statusTarget.textContent = `⚠️ Speech recognition error: ${e.error || 'unknown'}`
        }
        this.recognition.onend = () => {
          // auto-restart while recording to improve reliability
          if (this.isRecording && this.recognition) {
            try { this.recognition.start() } catch (_) {}
          }
        }
        try { this.recognition.start() } catch (_) {}
      }

      this.isRecording = true
      this.statusTarget.textContent = '🎙️ Recording...'
      this.toggleButtons(true)
    } catch (err) {
      console.error(err)
      this.statusTarget.textContent = '⚠️ Microphone permission denied'
    }
  }

  async stop() {
    this.isRecording = false
    if (this.recognition) {
      try { this.recognition.stop() } catch (_) {}
    }
    if (this.mediaRecorder) {
      const onStopHandler = async () => {
        const blob = new Blob(this.chunks, { type: this.mediaRecorder.mimeType || 'audio/webm' })
        const form = new FormData()
        form.append('audio', blob, 'recording.webm')
        form.append('raw_text', this.liveText)

        try {
          const resp = await fetch('/transcriptions', { method: 'POST', body: form })
          const json = await resp.json()

          // Prefer live text; if empty or unsupported, fetch server-side transcription
          if (this.liveText && this.liveText.trim().length > 0) {
            this.finalTarget.textContent = this.liveText
          } else {
            const showResp = await fetch(`/transcriptions/${json.id}`)
            const showJson = await showResp.json()
            this.finalTarget.textContent = showJson.raw_text || ''
          }

          const summaryResp = await fetch(`/transcriptions/${json.id}/summary`)
          const summaryJson = await summaryResp.json()

          this.statusTarget.textContent = '✅ Stopped'
          const summaryEl = document.createElement('div')
          summaryEl.innerText = summaryJson.summary || ''
          this.element.append(summaryEl)
        } catch (e) {
          console.error(e)
          this.statusTarget.textContent = '❌ Error saving transcription'
        } finally {
          // stop tracks
          if (this.stream) {
            this.stream.getTracks().forEach(t => t.stop())
          }
          this.toggleButtons(false)
        }
      }
      // bind before stopping to avoid missing the event
      this.mediaRecorder.onstop = onStopHandler
      try { this.mediaRecorder.stop() } catch (_) { /* already stopped */ }
    } else {
      this.toggleButtons(false)
    }
  }

  toggleButtons(isRecording) {
    // Try to disable/enable buttons if present in DOM order
    const buttons = this.element.querySelectorAll('button')
    if (buttons && buttons.length >= 2) {
      const startBtn = buttons[0]
      const stopBtn = buttons[1]
      startBtn.disabled = isRecording
      stopBtn.disabled = !isRecording
    }
  }
}
