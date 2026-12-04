# frozen_string_literal: true

require 'rails_helper'

class InterviewsMailerPreview < ActionMailer::Preview
  include FactoryBot::Syntax::Methods

  def interview_confirmation
    interview = build(:interview)
    InterviewsMailer.with(interview: interview).interview_confirmation
  end

  def interview_reschedule
    interview = build(:interview)
    InterviewsMailer.with(interview: interview).interview_reschedule
  end
end
