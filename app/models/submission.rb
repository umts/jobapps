# frozen_string_literal: true

class Submission < ApplicationRecord
  ETHNICITY_OPTIONS = ['White (Not of Hispanic origin)',
                       'American Indian/Alaska Native',
                       'Black or African American (Not of Hispanic origin)',
                       'Hispanic or Latino',
                       'Asian American',
                       'Native Hawaiian and Other Pacific Islander',
                       'Multiracial'].freeze
  GENDER_OPTIONS = %w[Male Female].freeze

  serialize :data, type: Array, coder: YAML

  belongs_to :position
  belongs_to :user
  has_one :interview, dependent: :destroy
  has_one :unavailability, dependent: :destroy
  has_one_attached :resume, dependent: :destroy

  accepts_nested_attributes_for :unavailability, :user, update_only: true

  validates :data, presence: true
  validates :ethnicity, inclusion: { in: ETHNICITY_OPTIONS }, allow_blank: true
  validates :gender, inclusion: { in: GENDER_OPTIONS }, allow_blank: true
  validates :note_for_later, presence: true, if: :saved_for_later
  validates :resume, presence: true, on: :create, if: -> { position&.resume_upload_enabled? }
  validate :position_accepts_applications, on: :create
  validate :questions_unchanged, on: :create
  validate :required_questions_answered, on: :create

  scope :pending, -> { where reviewed: false, saved_for_later: false }
  scope :saved, -> { where saved_for_later: true }

  def responses=(responses)
    responses = responses.to_h.stringify_keys
    @unknown_question_ids = responses.keys - questions.map { |question| question.id.to_s }
    self.data = questions.map do |question|
      [question.prompt, responses[question.id.to_s]&.to_s, question.data_type, question.id]
    end
  end

  def response_to(question)
    data.find { |_prompt, _response, _data_type, question_id| question_id == question.id }&.second
  end

  private

  def questions = position&.questions.to_a.sort_by(&:number)

  def position_accepts_applications
    errors.add :base, :not_accepting_applications if position && !position.active?
  end

  def questions_unchanged
    errors.add :base, :questions_changed if @unknown_question_ids.present?
  end

  def required_questions_answered
    return if @unknown_question_ids.present?

    unanswered = questions.select { |question| question.answer_required? && response_to(question).blank? }
    unanswered.each { |question| errors.add :base, :question_unanswered, prompt: question.prompt }
  end
end
