# frozen_string_literal: true

class Question < ApplicationRecord
  DATA_TYPES = %w[text number yes/no date heading explanation long-text phone-number].freeze
  UNANSWERED_DATA_TYPES = %w[heading explanation].freeze

  belongs_to :position, optional: true
  belongs_to :position_draft, optional: true

  validates :data_type, inclusion: { in: DATA_TYPES }, presence: true
  validates :number, presence: true
  validates :number, uniqueness: { scope: :position_id }, if: -> { position_id.present? }
  validates :number, uniqueness: { scope: :position_draft_id }, if: -> { position_draft_id.present? }
  validates :prompt, presence: true
  validate :belongs_to_position_or_draft

  def answer_required? = required? && UNANSWERED_DATA_TYPES.exclude?(data_type)

  private

  def belongs_to_position_or_draft
    return if position_id.present? ^ position_draft_id.present?

    errors.add :position_id, :or_draft_must_be_provided
  end
end
