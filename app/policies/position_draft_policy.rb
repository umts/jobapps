# frozen_string_literal: true

class PositionDraftPolicy < ApplicationPolicy
  def manage? = allowed_to?(:manage?, record.position)
end
