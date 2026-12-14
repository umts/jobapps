# frozen_string_literal: true

class DashboardPolicy < ApplicationPolicy
  def manage? = logged_in?

  def manager? = user&.managed_positions&.any? || false
  
  def applicant? = logged_in?
  def main? = logged_in?
end
