# frozen_string_literal: true

class InterviewsMailer < ApplicationMailer
  def interview_confirmation
    @interview = params[:interview]
    @user = @interview.user
    template = @interview.application_submission.position.application_template
    mail to: @user.email, reply_to: template&.email
  end

  def interview_reschedule
    @interview = params[:interview]
    @user = @interview.user
    template = @interview.application_submission.position.application_template
    mail to: @user.email, reply_to: template&.email
  end
end
