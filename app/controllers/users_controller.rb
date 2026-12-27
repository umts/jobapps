# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    authorize!
    respond_to do |format|
      format.json do
        @users = User.fuzzy_match(params[:q]&.downcase,
                                  User.arel_table[:first_name].lower,
                                  User.arel_table[:last_name].lower,
                                  User.arel_table[:entra_upn].lower)
                     .order(:first_name, :last_name)
                     .limit(10)
      end
    end
  end
end
