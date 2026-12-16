# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Maintenance tasks' do
  describe 'GET /maintenance_tasks' do
    subject(:call) { get '/maintenance_tasks' }

    let(:current_user) { create(:user, :admin) }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'when logged in as a manager' do
      let(:current_user) { create(:position_manager).user }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
