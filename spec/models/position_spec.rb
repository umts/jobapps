# frozen_string_literal: true

require 'rails_helper'

describe Position do
  describe '#create_draft' do
    subject(:call) { position.create_draft user }

    let :position do
      create(:position, :with_questions, not_hiring_text: 'Soon', active: false, eeo_enabled: false,
                                         email: 'something@example.com', unavailability_enabled: true,
                                         resume_upload_enabled: true)
    end
    let(:user) { create(:user) }

    context 'with a pre-existing draft belonging to user' do
      before do
        create(:position_draft, position:, user:)
      end

      it 'returns false' do
        expect(call).to be(false)
      end
    end

    context 'without a pre-existing draft' do
      it 'creates a position draft' do
        expect { call }.to change(PositionDraft, :count).by 1
      end

      it 'returns the draft' do
        expect(call).to be_a(PositionDraft)
      end

      it 'sets the user of the draft to the user argument' do
        expect(call.user).to eq(user)
      end

      it 'sets the position of the draft to the current one' do
        expect(call.position).to eq(position)
      end

      it 'copies the attributes of the position to the draft' do
        expect(call).to have_attributes(name: position.name, default_interview_location: 'Place',
                                        not_hiring_text: 'Soon', active: false, eeo_enabled: false,
                                        email: 'something@example.com', unavailability_enabled: true,
                                        resume_upload_enabled: true)
      end

      it 'adds the questions of the position to the draft' do
        expect(call.questions.size).to eq(position.questions.size)
      end

      it 'leaves the questions of the position alone' do
        expect { call }.not_to(change { position.reload.questions.to_a })
      end
    end
  end

  describe '#draft_belonging_to' do
    let(:user) { create(:user) }
    let(:position) { create(:position) }
    let!(:draft) { create(:position_draft, position:, user:) }

    before do
      create(:position_draft, position:, user: create(:user))
    end

    it 'returns the position draft belonging to the user' do
      expect(position.draft_belonging_to(user)).to eq(draft)
    end
  end

  describe '#draft_belonging_to?' do
    subject :call do
      position.draft_belonging_to? user
    end

    let(:position) { create(:position) }
    let(:user) { create(:user) }

    it 'returns false if a draft does not exist for the user in question' do
      expect(call).to be(false)
    end

    it 'returns true if a draft does exist for the user in question' do
      create(:position_draft, user:, position:)
      expect(call).to be(true)
    end
  end

  describe '#destroy' do
    let(:position) { create(:position, :with_questions) }

    it 'destroys its questions' do
      question = position.questions.first
      position.destroy
      expect(Question.where(id: question.id)).to be_empty
    end

    it 'destroys its drafts' do
      draft = create(:position_draft, position:)
      position.destroy
      expect(PositionDraft.where(id: draft.id)).to be_empty
    end
  end
end
