# frozen_string_literal: true

require 'rails_helper'

describe 'ApplicationTemplates' do
  let(:template) { create(:application_template) }

  describe 'GET /applications/:id' do
    subject(:submit) { get "/applications/#{template.slug}", params: params }

    let(:params) { {} }

    shared_examples 'an authorized template viewer' do |role|
      context "with #{role} privilege" do
        before { when_current_user_is role }

        it 'returns a successful response' do
          submit
          expect(response).to have_http_status(:ok)
        end

        context 'with a submission to preload from' do
          let(:record) { create(:application_submission, data: [['a question', 'an answer', 'data type', 1]]) }
          let(:params) { { load_id: record.id } }

          it 'returns a successful response' do
            submit
            expect(response).to have_http_status(:ok)
          end
        end
      end
    end

    it_behaves_like 'an authorized template viewer', :student
    it_behaves_like 'an authorized template viewer', :staff
    it_behaves_like 'an authorized template viewer', :admin
  end
end
