# frozen_string_literal: true

class PositionPolicy < ApplicationPolicy
  relation_scope do |relation|
    next relation if user&.admin?

    relation.joins(:position_managers).where(position_managers: { user: })
  end

  def manage? = manager_of?(record)

  def index? = user&.position_managers.present?

  def create? = false

  def apply? = logged_in?
end
