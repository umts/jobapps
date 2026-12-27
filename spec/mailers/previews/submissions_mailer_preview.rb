# frozen_string_literal: true

class SubmissionsMailerPreview < ActionMailer::Preview
  include FactoryBot::Syntax::Methods

  def received
    position = build_stubbed(:position, position_managers: [build_stubbed(:position_manager)])
    submission = build_stubbed(:submission, position:)
    SubmissionsMailer.with(submission:).received
  end

  def saved
    submission = build_stubbed(:submission, note_for_later: 'Some note for later')
    SubmissionsMailer.with(submission:).saved
  end

  def moved
    position = build_stubbed(:position, position_managers: [build_stubbed(:position_manager)])
    submissions = build_stubbed_list(:submission, 2, position:, note_for_later: 'Some note for later')
    SubmissionsMailer.with(position:, submissions:).moved
  end

  def denied_with_no_reason
    submission = build_stubbed(:submission, rejection_message: nil)
    SubmissionsMailer.with(submission:).denied
  end

  def denied_with_reason
    submission = build_stubbed(:submission, rejection_message: 'Some rejection message')
    SubmissionsMailer.with(submission:).denied
  end
end
