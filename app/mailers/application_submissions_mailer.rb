# frozen_string_literal: true

class ApplicationSubmissionsMailer < ApplicationMailer
  def application_denial
    @application_submission = params[:application_submission]
    mail_applicant
  end

  def send_note_for_later
    @application_submission = params[:application_submission]
    mail_applicant
  end

  def application_notification
    @position = params[:position]
    @applicant = params[:applicant]
    mail to: @position.position_managers.select(&:email).map { |manager| manager.user.email },
         subject: default_i18n_subject(position: @position.name)
  end

  def saved_application_notification
    @application_submission = params[:application_submission]
    mail to: @application_submission.email_to_notify
  end

  def saved_applications_notification
    @applications_by_position = params[:application_submissions].group_by(&:position)
    mail to: params[:email]
  end

  private

  def mail_applicant
    @user = @application_submission.user
    @position = @application_submission.position
    mail to: @user.email, reply_to: @position.application_template&.email
  end
end
