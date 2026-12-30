# frozen_string_literal: true

class PositionDraft < ApplicationRecord
  include HasQuestions

  belongs_to :position
  belongs_to :user
  has_many :questions, dependent: :destroy

  normalizes :email, with: ->(email) { email.presence }

  validates :name, presence: true
  validates :email, email: true
  validates :position_id, uniqueness: { scope: :user_id }

  def position_attributes = attributes.except('id', 'position_id', 'user_id', 'created_at', 'updated_at')
end
