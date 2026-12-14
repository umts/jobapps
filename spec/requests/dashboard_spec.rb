# frozen_string_literal: true

require 'rails_helper'

describe 'Dashboard' do
  let(:manager) { create(:position_manager).user }

  %w[/dashboard/main /].each do |path|
    describe "GET #{path}" do
      subject(:submit) { get path }

      context 'with a manager' do
        before { when_current_user_is manager }

        it { expect(submit).to redirect_to(manager_dashboard_path) }
      end

      context 'with an admin' do
        before { when_current_user_is :admin }

        it { expect(submit).to redirect_to(manager_dashboard_path) }
      end

      context 'with an applicant' do
        before { when_current_user_is :anyone }

        it { expect(submit).to redirect_to(applicant_dashboard_path) }
      end
    end
  end

  describe 'GET /dashboard/manager' do
    subject(:submit) do
      get '/dashboard/manager'
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'with a manager' do
      before { when_current_user_is manager }

      it { is_expected.to be_successful }
    end

    context 'with an admin' do
      before { when_current_user_is :admin }

      it { is_expected.to be_successful }
    end

    context 'with an applicant' do
      before { when_current_user_is :anyone }

      it { is_expected.to have_http_status(:forbidden) }
    end
  end

  describe 'GET /dashboard/applicant' do
    subject(:submit) do
      get '/dashboard/applicant'
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'with an applicant' do
      before { when_current_user_is :anyone }

      it { is_expected.to be_successful }
    end
  end
end
