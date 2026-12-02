# frozen_string_literal: true

require 'rails_helper'

describe InterviewsMailer do
  let(:from) { 'transit-it@admin.umass.edu' }

  describe '.interview_confirmation' do
    subject(:output) { described_class.with(interview: interview).interview_confirmation }

    let(:position) { create(:position) }

    let! :template do
      create(:application_template, position:, email: 'steve@sharklazers.com')
    end

    let :interview do
      application_submission = create(:application_submission, staff_note: 'note', position:)
      create(:interview, application_submission:)
    end

    it 'emails from the default address' do
      expect(output.from).to eq(Array(from))
    end

    it 'emails to the interviewee' do
      expect(output.to).to eq([interview.user.email])
    end

    it 'has a subject of interview confirmation' do
      expect(output.subject).to eq('Interview Confirmation')
    end

    it 'includes the date and time of the interview' do
      expect(output.body.encoded).to include(interview.scheduled.to_fs(:long_with_time))
    end

    it 'has the correct reply-to address' do
      expect(output.reply_to).to eq([template.email])
    end
  end

  describe '.interview_reschedule' do
    subject(:output) { described_class.with(interview: interview).interview_reschedule }

    let(:position) { create(:position) }

    let! :template do
      create(:application_template, position:, email: 'steve@sharklazers.com')
    end

    let :interview do
      application_submission = create(:application_submission, staff_note: 'note', position:)
      create(:interview, application_submission:)
    end

    it 'emails from the default address' do
      expect(output.from).to eq(Array(from))
    end

    it 'emails to the interviewee' do
      expect(output.to).to eq([interview.user.email])
    end

    it 'has a subject of interview rescheduled' do
      expect(output.subject).to eq('Interview Rescheduled')
    end

    it 'includes the date and time of the interview' do
      expect(output.body.encoded).to include(interview.scheduled.to_fs(:long_with_time))
    end

    it 'has the correct reply-to address' do
      expect(output.reply_to).to eq([template.email])
    end
  end
end
