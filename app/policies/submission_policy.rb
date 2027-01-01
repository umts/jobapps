# frozen_string_literal: true

class SubmissionPolicy < ApplicationPolicy
  def manage? = manager_of?(record.position)

  def show? = manage? || record.user == user

  def create? = logged_in?
end
