# frozen_string_literal: true

require 'rails_helper'

describe 'Users' do
  describe 'GET /users.json' do
    subject(:submit) do
      get '/users.json', params: { q: query }
      response
    end

    let(:query) { '' }
    let!(:user) { create(:user, first_name: 'Jane', last_name: 'Doe', email: 'jdoe@example.com') }

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager' do
      before { when_current_user_is create(:position_manager).user }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as an admin' do
      before { when_current_user_is create(:user, :admin, first_name: 'Ada', last_name: 'Admin') }

      it 'lists users as select options' do
        expect(submit.parsed_body).to include({ 'text' => 'Jane Doe, jdoe@example.com', 'value' => user.id.to_s })
      end

      context 'when searching by name' do
        let(:query) { 'jane doe' }

        it 'only lists matching users' do
          expect(submit.parsed_body.pluck('value')).to eq([user.id.to_s])
        end
      end

      context 'when searching by email' do
        let(:query) { 'jdoe@' }

        it 'only lists matching users' do
          expect(submit.parsed_body.pluck('value')).to eq([user.id.to_s])
        end
      end

      context 'when searching with a wildcard character' do
        let(:query) { '%' }

        it 'matches it literally' do
          expect(submit.parsed_body).to be_empty
        end
      end

      context 'with lots of users' do
        before { create_list(:user, 10) }

        it 'lists 10 at most' do
          expect(submit.parsed_body.size).to eq(10)
        end
      end
    end
  end
end
