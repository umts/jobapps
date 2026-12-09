# frozen_string_literal: true

class ApplicationTemplatesController < ApplicationController
  before_action :find_template

  def show
    authorize! @template
    @old_applications = Current.user.try(:old_applications, @template)
    @old_data = {}
    return unless params[:load_id]

    @old_data = ApplicationSubmission.find(params.expect(:load_id))
                                     .try :questions_hash || {}
  end

  private

  def find_template
    @template = ApplicationTemplate.friendly.find(params.expect(:id))
  end
end
