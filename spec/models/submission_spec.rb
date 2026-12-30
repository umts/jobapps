# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Submission do
  describe 'associations' do
    it { is_expected.to belong_to(:position) }
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_one(:interview).dependent(:destroy) }
    it { is_expected.to have_one(:unavailability).dependent(:destroy) }
    it { is_expected.to have_one_attached(:resume).dependent(:destroy) }
  end

  describe '#response_to' do
    let(:question) { create(:question) }

    it 'finds the response to the question' do
      submission = build(:submission, data: [['Why?', 'Because', 'text', question.id]])
      expect(submission.response_to(question)).to eq('Because')
    end

    it 'is nil when the question was not answered' do
      expect(build(:submission).response_to(question)).to be_nil
    end
  end

  describe 'validations' do
    subject { build(:submission) }

    it { is_expected.to validate_presence_of(:data) }

    it 'can still be updated after the position closes and its questions change' do
      submission = create(:submission)
      submission.position.update!(active: false, resume_upload_enabled: true)
      create(:question, position: submission.position, required: true)
      expect(described_class.find(submission.id).update(reviewed: true)).to be(true)
    end

    it { is_expected.to validate_inclusion_of(:ethnicity).in_array(Submission::ETHNICITY_OPTIONS).allow_blank }
    it { is_expected.to validate_inclusion_of(:gender).in_array(Submission::GENDER_OPTIONS).allow_blank }

    context 'when saved for later' do
      subject { build(:submission, saved_for_later: true) }

      it { is_expected.to validate_presence_of(:note_for_later) }
    end

    context 'when not saved for later' do
      subject { build(:submission, saved_for_later: false) }

      it { is_expected.not_to validate_presence_of(:note_for_later) }
    end
  end
end
