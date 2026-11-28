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

  accepts_nested_attributes_for :questions

  validates :name, presence: true
  validates :active, inclusion: { in: [true, false] }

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
end
