# frozen_string_literal: true

class Position < ApplicationRecord
  has_many :application_submissions, dependent: :restrict_with_error
  has_many :drafts, class_name: 'PositionDraft',
                    dependent: :destroy,
                    inverse_of: :position
  has_many :position_managers, dependent: :destroy
  has_many :questions, dependent: :destroy
  has_many :users, through: :position_managers

  has_many :interviews, through: :application_submissions
  has_many :managers, through: :position_managers, source: :user
  accepts_nested_attributes_for :position_managers, allow_destroy: true
  accepts_nested_attributes_for :questions

  validates :name, presence: true
  validates :active, inclusion: { in: [true, false] }

  scope :active, -> { where active: true }

  def create_draft(user)
    return false if draft_belonging_to?(user)

    excluded = %w[id created_at updated_at]
    common_attributes = (attribute_names & PositionDraft.attribute_names) - excluded
    draft = drafts.create attributes.slice(*common_attributes).merge(user:)
    questions.each do |question|
      new_question = question.dup
      new_question.assign_attributes position: nil,
                                     position_draft: draft
      new_question.save
    end
    draft
  end

  def draft_belonging_to(user)
    drafts.find_by user_id: user.id
  end

  def draft_belonging_to?(user)
    draft_belonging_to(user).present?
  end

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
