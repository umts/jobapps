# frozen_string_literal: true

class UserPolicy < ApplicationPolicy
  def index? = manager?

  def update? = logged_in? && record == user

  def view_entra? = false
end
