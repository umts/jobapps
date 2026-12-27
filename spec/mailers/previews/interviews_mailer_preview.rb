# frozen_string_literal: true

class InterviewsMailerPreview < ActionMailer::Preview
  include FactoryBot::Syntax::Methods

  def confirmed
    interview = build_stubbed(:interview)
    InterviewsMailer.with(interview:).confirmed
  end

  def rescheduled
    interview = build(:interview)
    InterviewsMailer.with(interview:).rescheduled
  end
end
