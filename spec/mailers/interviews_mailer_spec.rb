# frozen_string_literal: true

require 'rails_helper'

RSpec.describe InterviewsMailer do
  describe '#confirmed' do
    subject(:mail) { described_class.with(interview:).confirmed }

    let(:interview) do
      create(:interview, submission: create(:submission, position: create(:position, email: 'manager@example.com')))
    end

    it 'is sent to the interviewee' do
      expect(mail.to).to eq([interview.submission.user.email])
    end

    it 'uses the position email as the reply-to address' do
      expect(mail.reply_to).to eq([interview.submission.position.email])
    end

    it 'mentions the position in the subject' do
      expect(mail.subject).to include(interview.submission.position.name)
    end

    it 'includes the date and time of the interview' do
      expect(mail.body.encoded).to include(I18n.l(interview.scheduled))
    end
  end

  describe '#rescheduled' do
    subject(:mail) { described_class.with(interview:).rescheduled }

    let(:interview) do
      create(:interview, submission: create(:submission, position: create(:position, email: 'manager@example.com')))
    end

    it 'is sent to the interviewee' do
      expect(mail.to).to eq([interview.submission.user.email])
    end

    it 'uses the position email as the reply-to address' do
      expect(mail.reply_to).to eq([interview.submission.position.email])
    end

    it 'mentions the position in the subject' do
      expect(mail.subject).to include(interview.submission.position.name)
    end

    it 'includes the date and time of the interview' do
      expect(mail.body.encoded).to include(I18n.l(interview.scheduled))
    end
  end
end
