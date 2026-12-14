# frozen_string_literal: true

class InterviewsMailer < ApplicationMailer
  def interview_confirmation
    @interview = params[:interview]
    @user = @interview.user
    mail to: @user.email, reply_to: @interview.application_submission.position.email
  end

  def interview_reschedule
    @interview = params[:interview]
    @user = @interview.user
    mail to: @user.email, reply_to: @interview.application_submission.position.email
  end
end
