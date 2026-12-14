# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index? = user&.position_managers&.exists?
end
