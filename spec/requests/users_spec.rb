# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Users' do
  describe 'GET /users.json' do
    subject(:call) { get '/users.json', params: }

    let(:current_user) { create(:position_manager).user }
    let(:params) { {} }
    let!(:jane) { create(:user, first_name: 'Jane', last_name: 'Doe', entra_upn: 'janedoe@example.com') }
    let!(:john) { create(:user, first_name: 'John', last_name: 'Doe', entra_upn: 'johndoe@example.com') }

    before { 10.times { |n| create(:user, first_name: n, last_name: n, email: "#{n}@example.com") } }

    context 'with no query' do
      it 'responds successfully' do
        call
        expect(response).to be_successful
      end

      it 'returns 10 user options' do
        call
        expect(response.parsed_body.size).to eq(10)
      end
    end

    context 'when searching by name' do
      let(:params) { { q: 'doe' } }

      it 'responds successfully' do
        call
        expect(response).to be_successful
      end

      it 'returns matching users' do
        call
        expect(response.parsed_body).to contain_exactly(
          { text: 'Jane Doe (janedoe@example.com)', value: jane.id },
          { text: 'John Doe (johndoe@example.com)', value: john.id }
        )
      end
    end

    context 'when searching by email' do
      let(:params) { { q: 'doe janedoe@example.com' } }

      it 'responds successfully' do
        call
        expect(response).to be_successful
      end

      it 'returns matching users' do
        call
        expect(response.parsed_body).to contain_exactly({ text: 'Jane Doe (janedoe@example.com)', value: jane.id })
      end
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end
end
