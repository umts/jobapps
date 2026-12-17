# frozen_string_literal: true

class Position < ApplicationRecord
  extend FriendlyId

  friendly_id :name, use: :slugged

  has_many :drafts, class_name: 'PositionDraft', dependent: :destroy, inverse_of: :position
  has_many :position_managers, dependent: :destroy
  has_many :questions, dependent: :destroy
  has_many :submissions, dependent: :restrict_with_error

  has_many :managers, through: :position_managers, source: :user

  accepts_nested_attributes_for :position_managers, allow_destroy: true

  normalizes :email, with: ->(email) { email.presence }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :email, email: true

  scope :active, -> { where active: true }

  def selected_manager_ids = position_managers.reject(&:marked_for_destruction?).map(&:user_id)

  def selected_manager_ids=(user_ids)
    user_ids = user_ids.compact_blank.map(&:to_i).uniq
    kept_or_removed = position_managers.map do |manager|
      { id: manager.id, _destroy: user_ids.exclude?(manager.user_id) }
    end
    added = (user_ids - position_managers.map(&:user_id)).map { |user_id| { user_id: } }
    self.position_managers_attributes = kept_or_removed + added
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
