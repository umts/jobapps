# frozen_string_literal: true

class JobappsMailer < ApplicationMailer
  def application_denial(application_submission)
    @application_submission = application_submission
    @user = @application_submission.user
    mail to: @user.email, reply_to: @application_submission.position.email
  end

  def application_notification(position, applicant)
    @position = position
    @applicant = applicant
    mail to: position.position_managers.select(&:email).map { |manager| manager.user.email },
         subject: default_i18n_subject(position: position.name)
  end

  def interview_confirmation(interview)
    @interview = interview
    @user = interview.user
    mail to: @user.email, reply_to: interview.application_submission.position.email
  end

  def interview_reschedule(interview)
    @interview = interview
    @user = interview.user
    mail to: @user.email, reply_to: interview.application_submission.position.email
  end

  def send_note_for_later(application_submission)
    @user = application_submission.user
    @record = application_submission
    mail to: @user.email, reply_to: application_submission.position.email
  end

  def saved_application_notification(record)
    @record = record
    mail to: record.email_to_notify
  end

  def saved_applications_notification(records, email)
    @records = records
    mail to: email
  end
end
