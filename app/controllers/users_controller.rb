# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    authorize!
    users = User.search(params[:q]).limit(10)
    respond_to do |format|
      format.json { render json: users.map { |user| { text: user.name_and_email, value: user.id.to_s } } }
    end
  end
end
