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

  validates :data, presence: true
  validates :ethnicity, inclusion: { in: ETHNICITY_OPTIONS }, allow_blank: true
  validates :gender, inclusion: { in: GENDER_OPTIONS }, allow_blank: true
  validates :note_for_later, presence: true, if: :saved_for_later
end
