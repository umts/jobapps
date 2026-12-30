# frozen_string_literal: true

class PositionDraftsController < ApplicationController
  before_action :find_position
  before_action :find_draft, only: %i[show destroy publish]

  def show
    authorize! @draft
  end

  def update
    @draft = PositionDraft.find_or_initialize_by(position: @position, user: Current.user)
    authorize! @draft
    @draft.assign_attributes draft_params.except(:questions)
    if @draft.save_with_questions(question_params)
      flash_success_for(@draft)
      redirect_to params[:preview] ? position_draft_path(@position) : edit_position_path(@position)
    else
      render_editor
    end
  end

  def destroy
    authorize! @draft
    @draft.destroy
    flash_success_for(@draft)
    redirect_to edit_position_path(@position)
  end

  def publish
    authorize! @draft
    publisher = PositionPublisher.new(@draft)
    if publisher.publish
      flash_success_for(@position)
      redirect_to edit_position_path(@position)
    else
      flash_errors_for(publisher)
      redirect_to position_draft_path(@position)
    end
  end

  private

  def find_position
    @position = Position.friendly.find params.expect(:position_id)
  end

  def find_draft
    @draft = PositionDraft.find_by! position: @position, user: Current.user
  end

  def draft_params
    params.expect position: [:name, :default_interview_location, :not_hiring_text, :active, :email, :eeo_enabled,
                             :unavailability_enabled, :resume_upload_enabled,
                             { questions: [%i[prompt data_type required]] }]
  end

  def question_params = draft_params[:questions]&.values

  def render_editor
    @position.assign_attributes @draft.position_attributes
    @questions = question_params ? @draft.build_questions(question_params) : @draft.questions.sort_by(&:number)
    flash_errors_now_for(@draft)
    render 'positions/edit', status: :unprocessable_content
  end
end
