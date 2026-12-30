# frozen_string_literal: true

module HasQuestions
  extend ActiveSupport::Concern

  def save_with_questions(question_data)
    transaction do
      raise ActiveRecord::Rollback unless save

      replace_questions question_data if question_data
      raise ActiveRecord::Rollback if errors.any?

      true
    end
  end

  def replace_questions(question_data)
    questions.destroy_all
    build_questions(question_data).each do |question|
      questions << question
      question.errors.each { |error| errors.add :base, "Question #{question.number}: #{error.full_message}" }
    end
  end

  def build_questions(question_data)
    question_data.reject { |question_attributes| blank_question? question_attributes }
                 .map.with_index(1) { |question_attributes, number| Question.new question_attributes.merge(number:) }
  end

  private

  def blank_question?(question_attributes)
    question_attributes.values_at(:prompt, :data_type).all?(&:blank?)
  end
end
