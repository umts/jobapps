# frozen_string_literal: true

class DashboardController < ApplicationController

  def main
    authorize!
    if allowed_to?(:manager?, :dashboard)
      redirect_to manager_dashboard_path
    else
      redirect_to applicant_dashboard_path
    end
  end

  def manager
    authorize!
    @positions = authorized_scope(Position.all).order(:name).page(params[:page])
  end

  def applicant
    authorize!
    @positions = Position.order(:name)
    @applied_position_ids = Current.user.application_submissions.pluck(:position_id)
  end
end
