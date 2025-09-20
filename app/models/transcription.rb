class Transcription < ApplicationRecord
  has_one_attached :audio
  validates :status, presence: true

  attribute :status, :string, default: "pending"
  enum :status, { pending: "pending", processed: "processed", summarizing: "summarizing", failed: "failed" }
end
