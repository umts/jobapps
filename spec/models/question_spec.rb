# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Question do
  describe 'associations' do
    it { is_expected.to belong_to(:position).optional }
    it { is_expected.to belong_to(:position_draft).optional }
  end

  describe '#answer_required?' do
    it 'is true for a required question' do
      expect(build(:question, required: true)).to be_answer_required
    end

    it 'is false for an optional question' do
      expect(build(:question, required: false)).not_to be_answer_required
    end

    it 'is false for headings and explanations' do
      questions = %w[heading explanation].map { |data_type| build(:question, data_type:, required: true) }
      expect(questions).to all(have_attributes(answer_required?: false))
    end
  end

  describe 'validations' do
    subject(:question) { build(:question) }

    it { is_expected.to validate_inclusion_of(:data_type).in_array(described_class::DATA_TYPES) }
    it { is_expected.to validate_presence_of(:data_type) }
    it { is_expected.to validate_presence_of(:number) }
    it { is_expected.to validate_presence_of(:prompt) }

    it 'does not allow missing position and draft' do
      expect(question).not_to allow_value(nil)
        .for(:position_id)
        .with_message('or draft must be provided (but not both)')
    end

    context 'when attached to a position' do
      subject(:question) { build(:question, position: create(:position), position_draft: nil) }

      it { is_expected.to validate_uniqueness_of(:number).scoped_to(:position_id) }

      it 'does not allow a draft to be specified' do
        expect(question).not_to allow_value(1)
          .for(:position_draft_id)
          .against(:position_id)
          .with_message('or draft must be provided (but not both)')
      end
    end

    context 'when attached to a position draft' do
      subject(:question) { build(:question, position: nil, position_draft: create(:position_draft)) }

      it { is_expected.to validate_uniqueness_of(:number).scoped_to(:position_draft_id) }

      it 'does not allow a position to be specified' do
        expect(question).not_to allow_value(1)
          .for(:position_id)
          .with_message('or draft must be provided (but not both)')
      end
    end
  end
end
