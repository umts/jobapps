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

  describe 'validations' do
    subject { build(:submission) }

    it { is_expected.to validate_presence_of(:data) }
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
