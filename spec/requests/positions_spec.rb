# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Positions' do
  describe 'GET /' do
    subject(:call) { get '/' }

    let(:current_user) { create(:user) }

    context 'with no open positions or previous applications' do
      it 'responds successfully' do
        call
        expect(response).to be_successful
      end
    end

    context 'with open positions and previous applications' do
      before do
        create(:position, active: true)
        create(:submission, user: current_user)
      end

      it 'responds successfully' do
        call
        expect(response).to be_successful
      end
    end
  end

  describe 'GET /positions' do
    subject(:call) { get '/positions' }

    let(:current_user) { create(:position_manager).user }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end

    context 'when logged in as an admin' do
      let(:current_user) { create(:user, admin: true) }

      it 'responds successfully' do
        call
        expect(response).to be_successful
      end
    end
  end

  describe 'GET /positions/:slug' do
    subject(:call) { get "/positions/#{position.slug}" }

    let(:position) { create(:position) }
    let(:current_user) { create(:position_manager, position:).user }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /positions/new' do
    subject(:call) { get '/positions/new' }

    let(:current_user) { create(:user, :admin) }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'when logged in as a position manager' do
      let(:current_user) { create(:position_manager).user }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'GET /positions/:slug/edit' do
    subject(:call) { get "/positions/#{position.slug}/edit" }

    let(:position) { create(:position) }
    let(:current_user) { create(:position_manager, position:).user }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /positions' do
    subject(:submit) { post '/positions', params: { position: attributes } }

    let(:current_user) { create(:user, :admin) }
    let(:attributes) { {} }

    context 'with valid attributes' do
      let(:attributes) { { name: 'Test position' } }

      it 'creates a position' do
        expect { submit }.to change(Position, :count).by(1)
      end

      it 'creates a position with the given attributes' do
        submit
        expect(Position.last).to have_attributes(attributes)
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(Position.last))
      end
    end

    context 'with manager adjustments' do
      let(:manager) { create(:user) }
      let(:attributes) { { name: 'Test Position', selected_manager_ids: [manager.id.to_s] } }

      it 'creates a position' do
        expect { submit }.to change(Position, :count).by(1)
      end

      it 'creates a position with the given managers' do
        submit
        expect(Position.last.managers).to contain_exactly(manager)
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(Position.last))
      end
    end

    context 'with invalid attributes' do
      let(:attributes) { { name: '' } }

      it 'does not create a position' do
        expect { submit }.not_to change(Position, :count)
      end

      it 'responds with an unprocessable content status' do
        submit
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when logged in as a position manager' do
      let(:current_user) { create(:position_manager).user }

      it 'responds with a forbidden status' do
        submit
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'PATCH /positions/:slug' do
    subject(:submit) { patch "/positions/#{position.slug}", params: { position: attributes } }

    let!(:position) { create(:position) }
    let(:current_user) { create(:position_manager, position:).user }
    let(:attributes) { {} }

    context 'with valid attributes' do
      let(:attributes) { { name: 'Test position' } }

      it 'updates the position with the given attributes' do
        submit
        expect(position.reload).to have_attributes(attributes)
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(position))
      end
    end

    context 'with manager adjustments' do
      let(:manager) { create(:user) }
      let(:attributes) { { selected_manager_ids: [manager.id.to_s] } }

      it 'updates the position with the given managers' do
        submit
        expect(position.reload.managers).to contain_exactly(manager)
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(Position.last))
      end
    end

    context 'with invalid attributes' do
      let(:attributes) { { name: '' } }

      it 'does not update the position' do
        expect { submit }.not_to(change { position.reload.attributes })
      end

      it 'responds with an unprocessable content status' do
        submit
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        submit
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'DELETE /positions/:slug' do
    subject(:submit) { delete "/positions/#{position.slug}" }

    let!(:position) { create(:position) }
    let(:current_user) { create(:position_manager, position:).user }

    context 'with no dependents' do
      it 'deletes the position' do
        submit
        expect { position.reload }.to raise_error(ActiveRecord::RecordNotFound)
      end

      it 'redirects to all positions' do
        submit
        expect(response).to redirect_to(positions_path)
      end
    end

    context 'with dependent submissions' do
      before { create(:submission, position:) }

      it 'does not delete the position' do
        submit
        expect { position.reload }.not_to raise_error
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(position))
      end
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        submit
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
