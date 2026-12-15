# frozen_string_literal: true

class InterviewsMailer < ApplicationMailer
  before_action :set_interview

  def confirmed
    @interview = params[:interview]
    mail_interviewee
  end

  def rescheduled
    @interview = params[:interview]
    mail_interviewee
  end

  private

  def set_interview
    @interview = params[:interview]
  end

  def mail_interviewee
    mail to: @interview.submission.user.email,
         reply_to: @interview.submission.position.email,
         subject: t('.subject', position: @interview.submission.position.name)
  end
end
