# frozen_string_literal: true

class SubmissionsMailer < ApplicationMailer
  before_action :set_submission, only: %i[received saved denied]

  def received
    mail_managers
  end

  def saved
    mail_applicant
  end

  def moved
    @position = params[:position]
    @submissions = params[:submissions]
    mail_managers
  end

  def denied
    mail_applicant
  end

  private

  def set_submission
    @submission = params[:submission]
    @position = @submission.position
  end

  def mail_applicant
    mail to: @submission.user.email,
         reply_to: @position.email.presence,
         subject: t('.subject', position: @position.name)
  end

  def mail_managers
    emailable_managers = @position.position_managers.select(&:email).collect(&:user)
    return if emailable_managers.blank?

    mail to: emailable_managers.collect(&:email), subject: t('.subject', position: @position.name)
  end
end
