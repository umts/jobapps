# frozen_string_literal: true

class Position < ApplicationRecord
  has_one :application_template, dependent: :destroy
  has_many :application_submissions, dependent: :restrict_with_error
  has_many :position_managers, dependent: :destroy
  has_many :users, through: :position_managers

  has_many :interviews, through: :application_submissions
  has_many :managers, through: :position_managers, source: :user
  accepts_nested_attributes_for :position_managers, allow_destroy: true

  validates :name, presence: true

  def selected_manager_ids = position_managers.reject(&:marked_for_destruction?).map(&:user_id)

  def selected_manager_ids=(user_ids)
    user_ids = user_ids.compact_blank.map(&:to_i).uniq
    kept_or_removed = position_managers.map do |manager|
      { id: manager.id, _destroy: user_ids.exclude?(manager.user_id) }
    end
    added = (user_ids - position_managers.map(&:user_id)).map { |user_id| { user_id: } }
    self.position_managers_attributes = kept_or_removed + added
  end
end
