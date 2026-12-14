# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Position do
  describe 'associations' do
    it { is_expected.to have_many(:drafts).dependent(:destroy) }
    it { is_expected.to have_many(:position_managers).dependent(:destroy) }
    it { is_expected.to have_many(:questions).dependent(:destroy) }
    it { is_expected.to have_many(:submissions).dependent(:restrict_with_error) }
  end

  describe 'validations' do
    subject { build(:position) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:name).case_insensitive }
    it { is_expected.to allow_value('test@email.com').for(:email) }
    it { is_expected.not_to allow_value('not an email').for(:email).with_message('is not a valid email') }
  end
end
