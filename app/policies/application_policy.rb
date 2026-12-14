# frozen_string_literal: true

class ApplicationPolicy < ActionPolicy::Base
  include UMTS::Auth::Policy

  pre_check :allow_admins

  protected

  def logged_in? = user.present?

  def manager_of?(position) = user&.managed_positions&.include?(position)

  def admin? = user&.admin?

  private

  def allow_admins
    allow! if admin?
  end
end
