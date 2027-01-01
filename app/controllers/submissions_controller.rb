# frozen_string_literal: true

class SubmissionsController < ApplicationController
  before_action :find_position, except: :show
  before_action :initialize_submission, only: %i[new create]

  def index
    authorize! @position, to: :manage?
    submissions = @position.submissions.includes(:user).order(created_at: :desc)
    @pending_submissions = submissions.pending
    @saved_submissions = submissions.saved
  end

  def show
    @submission = Submission.find params.expect(:id)
    authorize! @submission
  end

  def new
    authorize! @submission
  end

  def create
    authorize! @submission
    @submission.assign_attributes submission_params
    if @submission.save
      SubmissionsMailer.with(submission: @submission).received.deliver_later
      flash_success_for('application')
      redirect_to root_path
    else
      flash_errors_now_for(@submission)
      render :new, status: :unprocessable_content
    end
  end

  private

  def find_position
    @position = Position.friendly.find params.expect(:position_id)
  end

  def initialize_submission
    @submission = Submission.new position: @position, user: Current.user, responses: {}
    @submission.build_unavailability if @position.unavailability_enabled?
  end

  def submission_params
    permitted = [{ user_attributes: [:email], responses: {} }]
    permitted.push :ethnicity, :gender if @position.eeo_enabled?
    permitted.push :resume if @position.resume_upload_enabled?
    permitted.push unavailability_attributes: Unavailability::DAYS.index_with([]) if @position.unavailability_enabled?
    params.expect submission: permitted
  end
end
