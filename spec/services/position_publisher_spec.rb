# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PositionPublisher do
  subject(:publisher) { described_class.new(draft) }

  let(:position) { create(:position, name: 'Operator') }
  let :settings do
    { name: 'Dispatcher', default_interview_location: 'Bus Garage', not_hiring_text: 'Soon', active: false,
      email: 'hiring@example.com', eeo_enabled: false, unavailability_enabled: true, resume_upload_enabled: true }
  end
  let(:draft) { create(:position_draft, position:, **settings) }

  before do
    create(:question, position:, number: 1, prompt: 'Live')
    create(:question, position: nil, position_draft: draft, number: 1, prompt: 'Why?')
    create(:question, position: nil, position_draft: draft, number: 2, prompt: 'When?')
  end

  describe '#publish' do
    context 'with a valid draft' do
      it 'returns true' do
        expect(publisher.publish).to be(true)
      end

      it 'copies the draft settings to the position' do
        publisher.publish
        expect(position.reload).to have_attributes(settings)
      end

      it 'keeps the position slug' do
        expect { publisher.publish }.not_to(change { position.reload.slug })
      end

      it 'replaces the position questions with the draft ones' do
        publisher.publish
        expect(position.reload.questions.sort_by(&:number).map(&:prompt)).to eq(%w[Why? When?])
      end

      it 'deletes the draft' do
        publisher.publish
        expect { draft.reload }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end

    context 'when the position does not save' do
      before { create(:position, name: 'Dispatcher') }

      it 'returns nil' do
        expect(publisher.publish).to be_nil
      end

      it 'says why' do
        publisher.publish
        expect(publisher.errors.full_messages).to eq(['Name has already been taken'])
      end

      it 'does not change the position questions' do
        expect { publisher.publish }.not_to(change { position.reload.questions.map(&:prompt) })
      end

      it 'keeps the draft' do
        publisher.publish
        expect(draft.reload.questions.count).to eq(2)
      end
    end

    context 'when a question does not move over' do
      before do
        question = draft.questions.find_by(number: 2)
        question.data_type = 'bogus'
        question.save(validate: false)
      end

      it 'returns nil' do
        expect(publisher.publish).to be_nil
      end

      it 'says which question' do
        publisher.publish
        expect(publisher.errors.full_messages).to eq(['Question 2: Response type is not included in the list'])
      end

      it 'does not change the position' do
        expect { publisher.publish }.not_to(change { position.reload.attributes })
      end

      it 'does not change the position questions' do
        expect { publisher.publish }.not_to(change { position.reload.questions.map(&:prompt) })
      end

      it 'keeps the draft' do
        publisher.publish
        expect(draft.reload.questions.count).to eq(2)
      end
    end
  end
end
