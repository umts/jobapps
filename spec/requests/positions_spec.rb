# frozen_string_literal: true

require 'rails_helper'

describe 'Positions' do
  let(:position) { create(:position) }
  let(:manager) { create(:position_manager, position:).user }
  let(:other_manager) { create(:position_manager).user }

  describe 'GET /positions' do
    subject(:submit) do
      get '/positions'
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager' do
      before { when_current_user_is manager }

      it { is_expected.to be_successful }
    end

    context 'when logged in as a user who manages nothing' do
      before { when_current_user_is create(:user) }

      it { is_expected.to be_successful }
    end

    context 'when logged in as an admin' do
      before do
        position
        when_current_user_is :admin
      end

      it { is_expected.to be_successful }
    end
  end

  describe 'GET /positions/:id' do
    subject(:submit) do
      get "/positions/#{position.id}"
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is other_manager }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it { is_expected.to be_successful }
    end
  end

  describe 'GET /positions/new' do
    subject(:submit) do
      get '/positions/new'
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager' do
      before { when_current_user_is manager }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as an admin' do
      before { when_current_user_is :admin }

      it { is_expected.to be_successful }
    end
  end

  describe 'POST /positions' do
    subject(:submit) do
      post '/positions', params: { position: attributes }
      response
    end

    let :attributes do
      { name: 'Operator', default_interview_location: 'Bus Garage', not_hiring_text: 'Soon', active: false,
        email: 'hiring@example.com', eeo_enabled: false, unavailability_enabled: true, resume_upload_enabled: true }
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager' do
      before { when_current_user_is manager }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as an admin' do
      before { when_current_user_is :admin }

      it 'creates the position with the given attributes' do
        submit
        expect(Position.find_by(name: 'Operator')).to have_attributes(attributes.except(:name))
      end

      it 'redirects to the edit page' do
        expect(submit).to redirect_to(edit_position_path(Position.find_by(name: 'Operator')))
      end

      it 'says the position was created' do
        submit
        expect(flash[:notice]).to eq('Successfully created position')
      end

      context 'with questions' do
        let :attributes do
          { name: 'Operator', questions: { '0' => { prompt: '' },
                                           '1' => { prompt: 'Why?', data_type: 'text', required: '1' } } }
        end

        it 'creates the position with those questions' do
          submit
          expect(Position.find_by(name: 'Operator').questions.map { |question| [question.number, question.prompt] })
            .to eq([[1, 'Why?']])
        end
      end

      context 'with invalid attributes' do
        let(:attributes) { { name: '' } }

        it 'does not create the position' do
          expect { submit }.not_to change(Position, :count)
        end

        it { is_expected.to have_http_status(:unprocessable_content) }
      end

      context 'with an invalid question' do
        let(:attributes) { { name: 'Operator', questions: { '1' => { prompt: 'Why?' } } } }

        it 'does not create the position' do
          expect { submit }.not_to change(Position, :count)
        end

        it { is_expected.to have_http_status(:unprocessable_content) }
      end
    end
  end

  describe 'GET /positions/:id/edit' do
    subject(:submit) do
      get "/positions/#{position.id}/edit"
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is other_manager }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it { is_expected.to be_successful }
    end
  end

  describe 'PATCH /positions/:id' do
    subject(:submit) do
      patch "/positions/#{position.id}", params: { position: attributes }
      response
    end

    let :attributes do
      { name: 'Operator', default_interview_location: 'Bus Garage', not_hiring_text: 'Soon', active: false,
        email: 'hiring@example.com', eeo_enabled: false, unavailability_enabled: true, resume_upload_enabled: true }
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is other_manager }

      it { is_expected.to have_http_status(:forbidden) }

      it 'does not update the position' do
        expect { submit }.not_to(change { position.reload.attributes })
      end
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it 'updates the position with the given attributes' do
        submit
        expect(position.reload).to have_attributes(attributes)
      end

      it 'redirects to the edit page' do
        expect(submit).to redirect_to(edit_position_path(position))
      end

      it 'says the position was updated' do
        submit
        expect(flash[:notice]).to eq('Successfully updated position')
      end

      context 'with invalid attributes' do
        let(:attributes) { { name: '' } }

        it 'does not update the position' do
          expect { submit }.not_to(change { position.reload.name })
        end

        it { is_expected.to have_http_status(:unprocessable_content) }
      end

      context 'with questions' do
        let :attributes do
          { name: 'Operator', questions: { '0' => { prompt: '' },
                                           '9' => { prompt: 'Why?', data_type: 'text', required: '1' },
                                           '2' => { prompt: '', data_type: '' },
                                           '5' => { prompt: 'When?', data_type: 'date', required: '0' } } }
        end

        before { create(:question, position:, prompt: 'Old') }

        it 'replaces the questions with the ones that were filled in, numbered in the order they were sent' do
          submit
          expect(position.reload.questions.map { |question| question.slice(:number, :prompt, :data_type, :required) })
            .to eq([{ 'number' => 1, 'prompt' => 'Why?', 'data_type' => 'text', 'required' => true },
                    { 'number' => 2, 'prompt' => 'When?', 'data_type' => 'date', 'required' => false }])
        end
      end

      context 'with every question removed' do
        let(:attributes) { { name: 'Operator', questions: { '0' => { prompt: '' } } } }

        before { create(:question, position:) }

        it 'removes them' do
          submit
          expect(position.reload.questions).to be_empty
        end
      end

      context 'without questions' do
        before { create(:question, position:, prompt: 'Old') }

        it 'leaves the questions alone' do
          submit
          expect(position.reload.questions.map(&:prompt)).to eq(['Old'])
        end
      end

      context 'with an invalid question' do
        let :attributes do
          { name: 'Operator', questions: { '1' => { prompt: 'Why?', data_type: 'text' }, '2' => { prompt: 'When?' } } }
        end

        before { create(:question, position:, prompt: 'Old') }

        it 'does not change the questions' do
          expect { submit }.not_to(change { position.reload.questions.map(&:prompt) })
        end

        it 'does not save the other changes' do
          expect { submit }.not_to(change { position.reload.name })
        end

        it 'says which question is invalid' do
          submit
          expect(flash[:alert]).to eq("Question 2: Response type can't be blank")
        end

        it { is_expected.to have_http_status(:unprocessable_content) }
      end
    end
  end

  describe 'DELETE /positions/:id' do
    subject(:submit) do
      delete "/positions/#{position.id}"
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is other_manager }

      it { is_expected.to have_http_status(:forbidden) }

      it 'does not delete the position' do
        position
        expect { submit }.not_to change(Position, :count)
      end
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it 'deletes the position' do
        expect { submit }.to change(Position, :count).by(-1)
      end

      it 'redirects to the positions list' do
        expect(submit).to redirect_to(positions_path)
      end

      it 'says the position was deleted' do
        submit
        expect(flash[:notice]).to eq('Successfully deleted position')
      end

      context 'when the position has applications' do
        before { create(:application_submission, position:) }

        it 'does not delete the position' do
          expect { submit }.not_to change(Position, :count)
        end

        it 'redirects back to the position' do
          expect(submit).to redirect_to(edit_position_path(position))
        end

        it 'says why it was not deleted' do
          submit
          expect(flash[:alert]).to include('application submissions')
        end
      end
    end
  end

  describe 'GET /positions/:id/saved_applications' do
    subject(:submit) do
      get "/positions/#{position.id}/saved_applications"
      response
    end

    it { is_expected.to have_http_status(:unauthorized) }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is other_manager }

      it { is_expected.to have_http_status(:forbidden) }
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it { is_expected.to be_successful }
    end
  end
end
