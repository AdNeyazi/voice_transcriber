require 'rails_helper'

RSpec.describe Transcription, type: :model do
  it 'is valid with a status' do
    t = Transcription.new(status: 'pending')
    expect(t).to be_valid
  end

  it 'is invalid without status' do
    t = Transcription.new(status: nil)
    expect(t).not_to be_valid
  end

  it 'defines the expected enum values' do
    expect(Transcription.statuses.keys).to contain_exactly('pending', 'processed', 'summarizing', 'failed')
  end
end
