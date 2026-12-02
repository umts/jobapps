# frozen_string_literal: true

require 'rails_helper'

describe PositionDraft do
  let(:draft) { create(:position_draft) }

  describe 'validations' do
    it 'requires a name' do
      expect(build(:position_draft, name: '')).not_to be_valid
    end

    it 'requires active to be true or false' do
      expect(build(:position_draft, active: nil)).not_to be_valid
    end

    it 'allows only one draft per user for a position' do
      expect(build(:position_draft, position: draft.position, user: draft.user)).not_to be_valid
    end
  end

  describe '#new_question' do
    subject(:call) { draft.new_question }

    before do
      create_list(:question, 3, position_draft: draft) do |question, i|
        question.update!(number: i + 1)
      end
    end

    it { is_expected.to be_new_record }

    it 'initializes a new question for the draft' do
      expect(call.position_draft).to eq(draft)
    end

    it 'initializes a new question with the correct number' do
      expect(call.number).to be(4)
    end
  end

  describe '#update_questions' do
    subject(:call) { draft.update_questions question_data }

    let(:question) { create(:question, position_draft: draft) }
    let(:new_prompt) { 'A new prompt' }
    let(:question_data) do
      [
        {
          number: question.number,
          prompt: new_prompt,
          data_type: question.data_type,
          required: question.required
        },
        {
          number: question.number + 1,
          prompt: 'A prompt',
          data_type: 'text',
          required: true
        }
      ]
    end

    it 'erases old questions' do
      call
      expect(draft.questions).not_to include(question)
    end

    it 'creates new ones with the given data' do
      call
      expect(draft.questions.map(&:prompt)).to contain_exactly('A new prompt', 'A prompt')
    end
  end

  describe '#update_position!' do
    subject(:call) { draft.update_position! }

    let(:position) { create(:position, created_at: 1.year.ago) }
    let :draft do
      create(:position_draft, position:, name: 'Operator', default_interview_location: 'Bus Garage',
                              not_hiring_text: 'Soon', active: false, eeo_enabled: false,
                              email: 'something@example.com', unavailability_enabled: true,
                              resume_upload_enabled: true)
    end

    it 'copies its attributes to the position' do
      call
      expect(position.reload).to have_attributes(name: 'Operator', default_interview_location: 'Bus Garage',
                                                 not_hiring_text: 'Soon', active: false, eeo_enabled: false,
                                                 email: 'something@example.com', unavailability_enabled: true,
                                                 resume_upload_enabled: true)
    end

    it 'does not change when the position was created' do
      expect { call }.not_to(change { position.reload.created_at })
    end

    it 'deletes all the questions in the position' do
      position_question = create(:question, position:)
      call
      expect(position.reload.questions).not_to include(position_question)
    end

    it 'moves the draft questions over to the position' do
      draft_question = create(:question, position_draft: draft)
      call
      expect(position.reload.questions).to include(draft_question)
    end

    it 'destroys itself' do
      call
      expect(described_class.where(id: draft.id)).to be_empty
    end
  end
end
