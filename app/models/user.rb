# frozen_string_literal: true

class User < ApplicationRecord
  has_many :interviews, dependent: :destroy
  has_many :application_submissions, dependent: :destroy
  has_many :positions, through: :position_managers
  has_many :position_managers, dependent: :destroy
  has_many :managed_positions, through: :position_managers, source: :position

  validates :email, :first_name, :last_name, presence: true
  validates :email,
            format: { with: /\A([^@\s]+)@((?:[-a-zA-Z0-9]+\.)+[a-zA-Z]{2,})\Z/ }
  validates :entra_uid, presence: true, uniqueness: { case_sensitive: true }

  default_scope { order :last_name, :first_name }

  scope :search, lambda { |query|
    pattern = "%#{sanitize_sql_like query.to_s}%"
    where("CONCAT(first_name, ' ', last_name) LIKE :pattern OR email LIKE :pattern", pattern:)
  }

  def full_name
    "#{first_name} #{last_name}"
  end
  alias name full_name

  def name_and_email
    "#{full_name}, #{email}"
  end

  def proper_name
    "#{last_name}, #{first_name}"
  end

  def old_applications(position)
    application_submissions.where(position_id: position.id)
  end
end
