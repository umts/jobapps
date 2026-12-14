# frozen_string_literal: true

require 'rails_helper'

class SubmissionsMailerPreview < ActionMailer::Preview
  include FactoryBot::Syntax::Methods

  def application_denial
    submission = build(:submission, rejection_message: "We don't want to hire you")
    SubmissionsMailer.with(submission: submission).application_denial
  end

  def application_notification
    position_manager = build(:position_manager, email: true)
    applicant = build(:user)
    SubmissionsMailer.with(position: position_manager.position,
                           applicant: applicant).application_notification
  end

  def saved_application_notification
    submission = build(:submission, created_at: 10.days.ago, note_for_later: "We're not ready.")
    SubmissionsMailer.with(submission: submission).saved_application_notification
  end

  def saved_applications_notification
    user = build(:user, admin: false)
    submissions = build_list(:position, 3).flat_map do |position|
      build_list(:submission, 3,
                 position:, created_at: 10.days.ago, note_for_later: "We're not at all ready.")
    end
    SubmissionsMailer.with(submissions: submissions,
                           user: user.email).saved_applications_notification
  end

  def send_note_for_later
    submission = build(:submission, note_for_later: 'You just have to wait.')
    SubmissionsMailer.with(submission: submission).send_note_for_later
  end
end
