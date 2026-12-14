# frozen_string_literal: true

class SubmissionsMailer < ApplicationMailer
  def application_denial
    @submission = params[:submission]
    mail_applicant
  end

  def send_note_for_later
    @submission = params[:submission]
    mail_applicant
  end

  def application_notification
    @position = params[:position]
    @applicant = params[:applicant]
    mail to: @position.position_managers.select(&:email).map { |manager| manager.user.email },
         subject: default_i18n_subject(position: @position.name)
  end

  def saved_application_notification
    @submission = params[:submission]
    mail to: @submission.email_to_notify
  end

  def saved_applications_notification
    @applications_by_position = params[:submissions].group_by(&:position)
    mail to: params[:email]
  end

  private

  def mail_applicant
    @user = @submission.user
    @position = @submission.position
    mail to: @user.email, reply_to: @position.email
  end
end
