# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Sessions' do
  describe 'GET /auth/entra_id/callback' do
    subject(:call) { get '/auth/entra_id/callback' }

    before do
      OmniAuth.config.mock_auth[:entra_id] = OmniAuth::AuthHash.new(
        provider: 'entra_id',
        uid: 'entra-uid-abc',
        info: { email: 'jane@umass.edu', first_name: 'Jane', last_name: 'Doe' },
        extra: { raw_info: { upn: 'jdoe@umass.edu' } }
      )
    end

    after { OmniAuth.config.mock_auth.clear }

    context 'when no user matches the entra_uid' do
      it 'creates the user' do
        expect { call }.to change(User, :count).by(1)
      end

      it 'creates the user with the given AD info' do
        call
        expect(User.last).to have_attributes(
          email: 'jane@umass.edu',
          entra_uid: 'entra-uid-abc',
          entra_upn: 'jdoe@umass.edu',
          first_name: 'Jane',
          last_name: 'Doe'
        )
      end
    end

    context 'when a user with the entra_uid exists' do
      let!(:user) do
        create(:user, entra_uid: 'entra-uid-abc', first_name: 'Old', last_name: 'Name', email: 'old@example.com')
      end

      it 'does not create another user' do
        expect { call }.not_to change(User, :count)
      end

      it 'syncs their names and upn with the given AD info' do
        call
        expect(user.reload).to have_attributes(first_name: 'Jane', last_name: 'Doe', entra_upn: 'jdoe@umass.edu')
      end

      it 'leaves their email untouched' do
        expect { call }.not_to change { user.reload.email }.from(user.email)
      end
    end
  end
end
