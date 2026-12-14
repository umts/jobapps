# frozen_string_literal: true

class PositionDraft < ApplicationRecord
  has_many :questions, dependent: :destroy
  accepts_nested_attributes_for :questions
  belongs_to :position
  belongs_to :user

  validates :position, uniqueness: { scope: :user_id }
  validates :name, presence: true
  validates :active, inclusion: { in: [true, false] }

  def new_question
    Question.new position_draft: self, number: new_question_number
  end

  def update_position!
    position.update attributes.except('id', 'position_id', 'user_id', 'created_at', 'updated_at')
    position.questions.delete_all
    # We know it does.
    # rubocop:disable-next Rails/SkipsModelValidations
    questions.update_all position_id: position.id,
                         position_draft_id: nil
    delete
  end

  def update_questions(question_data)
    return if question_data.blank?

    transaction do
      questions.destroy_all
      question_data.each do |question_attributes|
        questions.create question_attributes
      end
    end
  end

  private

  def new_question_number
    (questions.last&.number || 0) + 1
  end
end
