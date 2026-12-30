# frozen_string_literal: true

class SubmissionPolicy < ApplicationPolicy
  def create? = logged_in?
end
