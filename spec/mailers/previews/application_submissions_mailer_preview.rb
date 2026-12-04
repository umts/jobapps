# frozen_string_literal: true

require 'rails_helper'

class ApplicationSubmissionsMailerPreview < ActionMailer::Preview
  include FactoryBot::Syntax::Methods

  def application_denial
    application_submission = build(:application_submission, rejection_message: "We don't want to hire you")
    ApplicationSubmissionsMailer.with(application_submission: application_submission).application_denial
  end

  def application_notification
    position_manager = build(:position_manager, email: true)
    applicant = build(:user)
    ApplicationSubmissionsMailer.with(position: position_manager.position,
                                      applicant: applicant).application_notification
  end

  def saved_application_notification
    application_submission = build(:application_submission, created_at: 10.days.ago, note_for_later: "We're not ready.")
    ApplicationSubmissionsMailer.with(application_submission: application_submission).saved_application_notification
  end

  def saved_applications_notification
    user = build(:user, admin: false)
    application_submissions = build_list(:position, 3).flat_map do |position|
      build_list(:application_submission, 3,
                 position:, created_at: 10.days.ago, note_for_later: "We're not at all ready.")
    end
    ApplicationSubmissionsMailer.with(application_submissions: application_submissions,
                                      user: user.email).saved_applications_notification
  end

  def send_note_for_later
    application_submission = build(:application_submission, note_for_later: 'You just have to wait.')
    ApplicationSubmissionsMailer.with(application_submission: application_submission).send_note_for_later
  end
end
