# frozen_string_literal: true

class PositionPublisher
  include ActiveModel::Validations

  def initialize(draft)
    @draft = draft
    @position = draft.position
  end

  def publish
    Position.transaction do
      publish_settings
      publish_questions
      raise ActiveRecord::Rollback if errors.any?

      @draft.reload.destroy!
      true
    end
  end

  private

  def publish_settings
    errors.merge!(@position) unless @position.update(@draft.position_attributes)
  end

  def publish_questions
    @position.questions.destroy_all
    @draft.questions.each do |question|
      next if question.update(position: @position, position_draft: nil)

      question.errors.each { |error| errors.add :base, "Question #{question.number}: #{error.full_message}" }
    end
  end
end
