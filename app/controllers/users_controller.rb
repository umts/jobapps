# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    authorize!
    respond_to do |format|
      format.json { @users = User.fuzzy_match(params[:q], :first_name, :last_name, :email).limit(10) }
    end
  end
end
