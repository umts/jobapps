# frozen_string_literal: true

class PositionsController < ApplicationController
  before_action :find_position, only: %i[show edit update destroy]
  before_action :initialize_position, only: %i[new create]

  def index
    authorize!
    @positions = authorized_scope(Position.all).order(:name).page(params[:page])
  end

  def show
    authorize! @position
  end

  def new
    authorize! @position
  end

  def edit
    authorize! @position
    @draft = PositionDraft.find_or_initialize_by(position: @position, user: Current.user)
    return if @draft.new_record?

    @position.assign_attributes @draft.position_attributes
    @questions = @draft.questions.sort_by(&:number)
  end

  def create
    authorize! @position
    @position.assign_attributes position_params.except(:questions)
    if @position.save_with_questions(question_params)
      flash_success_for(@position)
      redirect_to edit_position_path(@position)
    else
      @questions = @position.build_questions(question_params) if question_params
      flash_errors_now_for(@position)
      render :new, status: :unprocessable_content
    end
  end

  def update
    authorize! @position
    if @position.update(manager_params)
      flash_success_for(@position)
    else
      flash_errors_for(@position)
    end
    redirect_to edit_position_path(@position)
  end

  def destroy
    authorize! @position
    if @position.destroy
      flash_success_for(@position)
      redirect_to positions_path
    else
      flash_errors_for(@position)
      redirect_to edit_position_path(@position)
    end
  end

  def apply
    authorize!
    @submissions = Current.user.submissions.joins(:position).order('positions.name')
    @positions = Position.active.where.not(id: @submissions.select(:position_id)).order(:name)
  end

  private

  def find_position
    @position = Position.friendly.find params.expect(:id)
  end

  def initialize_position
    @position = Position.new
  end

  def position_params
    params.expect position: [:name, :default_interview_location, :not_hiring_text, :active, :email, :eeo_enabled,
                             :unavailability_enabled, :resume_upload_enabled, { selected_manager_ids: [] },
                             { questions: [%i[prompt data_type required]] }]
  end

  def question_params = position_params[:questions]&.values

  def manager_params = params.expect(position: [{ selected_manager_ids: [] }])
end
