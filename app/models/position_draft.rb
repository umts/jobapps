# frozen_string_literal: true

class PositionDraft < ApplicationRecord
  belongs_to :position
  belongs_to :user
  has_many :questions, dependent: :destroy

  validates :name, presence: true
  validates :position_id, uniqueness: { scope: :user_id }
end
