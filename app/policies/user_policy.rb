# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index? = manager?
end
