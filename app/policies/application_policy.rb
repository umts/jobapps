# frozen_string_literal: true

class ApplicationPolicy < ActionPolicy::Base
  include UMTS::Auth::Policy

  pre_check :allow_admins

  protected

  def logged_in? = user.present?

  def manager? = logged_in? && user.managed_positions.present?

  def manager_of?(position) = logged_in? && user.managed_positions.include?(position)

  def admin? = logged_in? && user.admin?

  private

  def allow_admins
    allow! if admin?
  end
end
