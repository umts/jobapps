# frozen_string_literal: true

class ProfilesController < ApplicationController
  before_action :find_user

  def edit
    authorize! @user || User, to: :update?
  end

  def update
    authorize! @user || User, to: :update?
    if @user.update user_params
      flash_success_for(@user)
      redirect_to edit_profile_path
    else
      flash_errors_now_for(@user)
      render :edit, status: :unprocessable_content
    end
  end

  private

  def find_user
    @user = Current.user
    @user&.position_managers&.load
  end

  def user_params
    params.expect user: [:email, { position_managers_attributes: [%i[id email]] }]
  end
end
