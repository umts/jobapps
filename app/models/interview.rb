# frozen_string_literal: true

class Interview < ApplicationRecord
  belongs_to :submission
  belongs_to :user

  validates :location, presence: true
  validates :scheduled, presence: true
  validates :submission_id, uniqueness: true
end
