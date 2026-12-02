# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  # Managers search users to pick other managers
  def index? = user&.position_managers&.exists?
end
