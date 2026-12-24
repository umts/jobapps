# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Profiles' do
  let(:current_user) { create(:user) }

  describe 'GET /profile/edit' do
    subject(:call) do
      get '/profile/edit'
      response
    end

    it { is_expected.to be_successful }

    it 'links to the profile page from the navbar' do
      call
      expect(response.body).to include(edit_profile_path)
    end

    context 'when logged out' do
      let(:current_user) { nil }

      it { is_expected.to have_http_status(:unauthorized) }
    end

    context 'when logged in as a non-admin' do
      let(:current_user) { create(:user, entra_upn: 'someone@example.com') }

      it 'hides the Entra fields' do
        call
        expect(response.body).not_to include('someone@example.com')
      end
    end

    context 'when logged in as an admin' do
      let(:current_user) { create(:user, :admin, entra_upn: 'admin@example.com') }

      it 'shows the Entra fields' do
        call
        expect(response.body).to include('admin@example.com')
      end
    end

    context 'when the user manages nothing' do
      it 'hides the notifications section' do
        call
        expect(response.body).not_to include('Email notifications')
      end
    end

    context 'when the user manages a position' do
      let!(:position_manager) { create(:position_manager, user: current_user) }

      it 'shows the notifications section with the position name' do
        call
        expect(response.body).to include('Email notifications').and include(position_manager.position.name)
      end
    end
  end

  describe 'PATCH /profile' do
    subject(:call) do
      patch '/profile', params: { user: attributes }
      response
    end

    let(:attributes) { { email: 'new@example.com' } }

    it { is_expected.to redirect_to(edit_profile_path) }

    it 'updates the email' do
      call
      expect(current_user.reload.email).to eq('new@example.com')
    end

    context 'when logged out' do
      let(:current_user) { nil }

      it { is_expected.to have_http_status(:unauthorized) }
    end

    context 'with an invalid email' do
      let(:attributes) { { email: 'nope' } }

      it { is_expected.to have_http_status(:unprocessable_content) }

      it 'does not update the email' do
        expect { call }.not_to(change { current_user.reload.email })
      end
    end

    context 'when the user manages a position' do
      let!(:position_manager) { create(:position_manager, user: current_user) }
      let(:attributes) do
        { position_managers_attributes: { '0' => { id: position_manager.id, email: '0' } } }
      end

      it 'updates their email preference' do
        expect { call }.to change { position_manager.reload.email }.from(true).to(false)
      end

      it 'ignores name changes' do
        patch '/profile', params: { user: { first_name: 'Someone' } }
        expect(current_user.reload.first_name).not_to eq('Someone')
      end
    end

    context "with another user's position manager id" do
      let!(:other) { create(:position_manager) }
      let(:attributes) do
        { position_managers_attributes: { '0' => { id: other.id, email: '0' } } }
      end

      it { is_expected.to have_http_status(:not_found) }

      it "does not change the other user's preference" do
        call
        expect(other.reload.email).to be true
      end
    end

    context 'when trying to add a new manager row' do
      let(:position) { create(:position) }
      let(:attributes) do
        { position_managers_attributes: { '0' => { position_id: position.id, email: '1' } } }
      end

      it 'does not create it' do
        expect { call }.not_to change(PositionManager, :count)
      end
    end
  end
end
