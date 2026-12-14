# frozen_string_literal: true

class Question < ApplicationRecord
  belongs_to :position, optional: true
  belongs_to :position_draft, optional: true

  DATA_TYPES = %w[text
                  number
                  yes/no
                  date
                  heading
                  explanation
                  long-text
                  phone-number].freeze

  validate :belongs_to_position_or_draft

  validates :data_type,
            :number,
            :prompt,
            presence: true
  validates :required, inclusion: { in: [true, false], message: :true_false }
  # No questions in one position with the same number
  validates :number, uniqueness: { scope: :position,
                                   if: -> { position.present? } }
  validates :number,
            uniqueness: { scope: :position_draft,
                          if: -> { position_draft.present? } }

  default_scope { order :number }
  scope :not_new, -> { where.not id: nil }

  def date?
    data_type == 'date'
  end

  def explanation?
    data_type == 'explanation'
  end

  def heading?
    data_type == 'heading'
  end

  def takes_placeholder?
    %w[text date].include? data_type
  end

  def unique_data_type_name
    "data_type_#{number - 1}"
  end

  def unique_prompt_name
    "prompt_#{number - 1}"
  end

  def unique_name
    "response_#{number - 1}"
  end

  private

  # must have position or position draft, but not both
  def belongs_to_position_or_draft
    return if position.present? ^ position_draft.present?

    errors.add :base, 'You must specify either a position or a draft, but not both'
  end
end
