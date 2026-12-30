# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Position drafts' do
  let!(:position) { create(:position, name: 'Operator') }
  let(:current_user) { create(:position_manager, position:).user }

  describe 'GET /positions/:slug/draft' do
    subject(:call) { get "/positions/#{position.slug}/draft" }

    context 'with a draft' do
      before { create(:position_draft, position:, user: current_user) }

      it 'responds successfully' do
        call
        expect(response).to be_successful
      end
    end

    context 'when only someone else has a draft' do
      before { create(:position_draft, position:) }

      it 'responds with a not found status' do
        call
        expect(response).to have_http_status(:not_found)
      end
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      before { create(:position_draft, position:, user: current_user) }

      it 'responds with a forbidden status' do
        call
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'PATCH /positions/:slug/draft' do
    subject(:submit) { patch "/positions/#{position.slug}/draft", params: { position: attributes }.merge(extra) }

    let(:extra) { {} }
    let :attributes do
      { name: 'Dispatcher', default_interview_location: 'Bus Garage', not_hiring_text: 'Soon', active: false,
        email: 'hiring@example.com', eeo_enabled: false, unavailability_enabled: true, resume_upload_enabled: true }
    end

    context 'with valid attributes' do
      it 'saves them to your draft' do
        submit
        expect(PositionDraft.find_by(position:, user: current_user)).to have_attributes(attributes)
      end

      it 'does not change the position' do
        expect { submit }.not_to(change { position.reload.attributes })
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(position))
      end
    end

    context 'when previewing' do
      let(:extra) { { preview: true } }

      it 'redirects to the preview' do
        submit
        expect(response).to redirect_to(position_draft_path(position))
      end
    end

    context 'when you already have a draft' do
      let!(:draft) { create(:position_draft, position:, user: current_user, name: 'Old') }

      it 'updates it' do
        expect { submit }.to change { draft.reload.name }.from('Old').to('Dispatcher')
      end

      it 'does not make another one' do
        expect { submit }.not_to change(PositionDraft, :count)
      end
    end

    context 'when someone else has a draft' do
      let!(:other_draft) { create(:position_draft, position:, name: 'Theirs') }

      it 'leaves theirs alone' do
        expect { submit }.not_to(change { other_draft.reload.attributes })
      end
    end

    context 'with a blank email' do
      let(:attributes) { { name: 'Dispatcher', email: '' } }

      it 'saves the email as nil' do
        submit
        expect(PositionDraft.find_by(position:, user: current_user).email).to be_nil
      end
    end

    context 'with questions' do
      let :attributes do
        { name: 'Dispatcher', questions: { '0' => { prompt: '' },
                                           '9' => { prompt: 'Why?', data_type: 'text', required: '1' },
                                           '2' => { prompt: '', data_type: '' },
                                           '5' => { prompt: 'When?', data_type: 'date', required: '0' } } }
      end

      before { create(:question, position:, prompt: 'Live') }

      it 'saves the ones that were filled in to your draft, numbered in the order they were sent' do
        submit
        expect(PositionDraft.find_by(position:, user: current_user).questions.order(:number)
                            .map { |question| question.slice(:number, :prompt, :data_type, :required) })
          .to eq([{ 'number' => 1, 'prompt' => 'Why?', 'data_type' => 'text', 'required' => true },
                  { 'number' => 2, 'prompt' => 'When?', 'data_type' => 'date', 'required' => false }])
      end

      it 'leaves the position questions alone' do
        expect { submit }.not_to(change { position.reload.questions.map(&:prompt) })
      end
    end

    context 'with every question removed from a draft' do
      let(:attributes) { { name: 'Dispatcher', questions: { '0' => { prompt: '' } } } }
      let!(:draft) { create(:position_draft, position:, user: current_user) }

      before { create(:question, position: nil, position_draft: draft) }

      it 'removes them' do
        submit
        expect(draft.reload.questions).to be_empty
      end
    end

    context 'without questions' do
      let!(:draft) { create(:position_draft, position:, user: current_user) }

      before { create(:question, position: nil, position_draft: draft, prompt: 'Saved') }

      it 'leaves the draft questions alone' do
        expect { submit }.not_to(change { draft.reload.questions.map(&:prompt) })
      end
    end

    context 'with invalid attributes' do
      let(:attributes) { { name: '' } }

      it 'does not save a draft' do
        expect { submit }.not_to change(PositionDraft, :count)
      end

      it 'responds with an unprocessable content status' do
        submit
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'with an invalid question' do
      let :attributes do
        { name: 'Dispatcher',
          questions: { '1' => { prompt: 'Why?', data_type: 'text' }, '2' => { prompt: 'When?' } } }
      end
      let!(:draft) { create(:position_draft, position:, user: current_user, name: 'Old') }

      before { create(:question, position: nil, position_draft: draft, prompt: 'Saved') }

      it 'does not change the draft questions' do
        expect { submit }.not_to(change { draft.reload.questions.map(&:prompt) })
      end

      it 'does not save the other changes' do
        expect { submit }.not_to(change { draft.reload.name })
      end

      it 'says which question is invalid' do
        submit
        expect(flash[:alert]).to include("Question 2: Response type can't be blank")
      end

      it 'responds with an unprocessable content status' do
        submit
        expect(response).to have_http_status(:unprocessable_content)
      end
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'does not save a draft' do
        expect { submit }.not_to change(PositionDraft, :count)
      end

      it 'responds with a forbidden status' do
        submit
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'DELETE /positions/:slug/draft' do
    subject(:submit) { delete "/positions/#{position.slug}/draft" }

    let!(:draft) { create(:position_draft, position:, user: current_user) }

    it 'deletes your draft' do
      submit
      expect { draft.reload }.to raise_error(ActiveRecord::RecordNotFound)
    end

    it 'leaves other drafts alone' do
      other_draft = create(:position_draft, position:)
      submit
      expect { other_draft.reload }.not_to raise_error
    end

    it 'redirects to the position editor' do
      submit
      expect(response).to redirect_to(edit_position_path(position))
    end

    context 'when logged in as an applicant' do
      let(:current_user) { create(:user) }

      it 'responds with a forbidden status' do
        submit
        expect(response).to have_http_status(:forbidden)
      end
    end
  end

  describe 'POST /positions/:slug/draft/publish' do
    subject(:submit) { post "/positions/#{position.slug}/draft/publish" }

    let(:draft_user) { current_user }

    before { create(:position_draft, position:, user: draft_user, name: 'Dispatcher', active: false) }

    context 'with a valid draft' do
      it 'publishes it to the position' do
        submit
        expect(position.reload).to have_attributes(name: 'Dispatcher', active: false)
      end

      it 'redirects to the position editor' do
        submit
        expect(response).to redirect_to(edit_position_path(position))
      end

      it 'says the position was published' do
        submit
        expect(flash[:notice]).to eq('Successfully published position')
      end
    end

    context 'with a draft that cannot be published' do
      before { create(:position, name: 'Dispatcher') }

      it 'does not change the position' do
        expect { submit }.not_to(change { position.reload.attributes })
      end

      it 'redirects to the preview' do
        submit
        expect(response).to redirect_to(position_draft_path(position))
      end

      it 'says why' do
        submit
        expect(flash[:alert]).to eq('Name has already been taken')
      end

      it 'keeps your draft' do
        expect { submit }.not_to change(PositionDraft, :count)
      end
    end

    context 'when only someone else has a draft' do
      let(:draft_user) { create(:user) }

      it 'does not change the position' do
        expect { submit }.not_to(change { position.reload.attributes })
      end

      it 'responds with a not found status' do
        submit
        expect(response).to have_http_status(:not_found)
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
