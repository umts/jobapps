# frozen_string_literal: true

require 'rails_helper'

describe Interview do
  describe 'send_confirmation callback' do
    let(:interview) { build(:interview) }

    it 'enqueues the interview confirmation mail when interview is created' do
      expect { interview.save! }.to have_enqueued_mail(InterviewsMailer, :interview_confirmation)
        .with(params: { interview: interview, user: interview.user }, args: [])
    end
  end

  describe 'resend_confirmation callback' do
    let(:interview) { create(:interview) }

    it 'enqueues the reschedule email when the location changes' do
      expect do
        interview.update(location: 'another location')
      end.to have_enqueued_mail(InterviewsMailer, :interview_reschedule)
        .with(params: { interview: interview, user: interview.user }, args: [])
    end

    it 'enqueues the rescheduled email when the scheduled time changes' do
      expect do
        interview.update(scheduled: 1.day.from_now.to_datetime)
      end.to have_enqueued_mail(InterviewsMailer, :interview_reschedule)
        .with(params: { interview: interview, user: interview.user }, args: [])
    end

    it 'does not send anything if completed changes' do
      interview.toggle :completed
      expect { interview.toggle :completed }.not_to have_enqueued_mail(InterviewsMailer, :interview_reschedule)
    end
  end

  describe '#calendar_title' do
    let(:interview) { build(:interview, location: 'Anywhere') }

    it 'is titleized (starts with a capital letter)' do
      expect(interview.calendar_title).to match(/^[[:upper:]]/)
    end

    it 'includes the name of interviewee' do
      interviewee = interview.user
      expect(interview.calendar_title).to include(interviewee.first_name, interviewee.last_name)
    end
  end

  describe '#information' do
    let(:interview) { build(:interview) }

    it 'includes the formatted date and time' do
      expect(interview.information).to include interview.scheduled.to_fs(:long_with_time)
    end

    it 'includes the location' do
      expect(interview.information).to include interview.location
    end

    it 'includes the name of interviewee if so requested' do
      user = interview.user
      expect(interview.information(include_name: true)).to include(user.first_name, user.last_name)
    end
  end

  describe '#pending?' do
    it 'returns true if interview has not been completed' do
      interview = build(:interview, completed: false)
      expect(interview).to be_pending
    end

    it 'returns false if interview has been completed' do
      interview = create(:interview, completed: true)
      expect(interview).not_to be_pending
    end
  end
end
