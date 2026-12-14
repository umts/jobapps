# frozen_string_literal: true

class User < ApplicationRecord
  has_many :interviews, dependent: :restrict_with_error
  has_many :position_drafts, dependent: :destroy
  has_many :position_managers, dependent: :destroy
  has_many :submissions, dependent: :restrict_with_error

  has_many :managed_positions, through: :position_managers, source: :position

  validates :email, presence: true, email: true
  validates :entra_uid, presence: true, uniqueness: { case_sensitive: true }
  validates :first_name, presence: true
  validates :last_name, presence: true

  def name = "#{first_name} #{last_name}"
end
