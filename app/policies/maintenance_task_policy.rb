# frozen_string_literal: true

class MaintenanceTaskPolicy < ApplicationPolicy
  alias_rule :index?, to: :manage?

  def manage? = false
end
