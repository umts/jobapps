# frozen_string_literal: true

class InterviewsController < ApplicationController
  before_action :find

  def complete
    authorize! @interview
    params.permit(:hired, :interview_note)
    if @interview.update completed: true
      flash[:message] = t('.success')
      if params[:hired].present?
        @interview.update hired: true
      else
        @interview.update hired: false,
                          interview_note: params[:interview_note]
      end
      redirect_to manager_dashboard_path
    else
      show_errors @interview
    end
  end

  def reschedule
    authorize! @interview
    params.require :scheduled
    params.require :location
    if @interview.update scheduled: params[:scheduled],
                         location: params[:location]
      flash[:message] = t('.success')
      redirect_to manager_dashboard_path
    else
      show_errors @interview
    end
  end

  def show
    authorize! @interview
    respond_to do |format|
      format.ics do
        render plain: @interview.ical.to_ical, content_type: 'text/calendar'
      end
    end
  end

  private

  def find
    @interview = Interview.find params.expect(:id)
  end
end
