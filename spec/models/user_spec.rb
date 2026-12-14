# frozen_string_literal: true

require 'rails_helper'

RSpec.describe User do
  describe 'associations' do
    it { is_expected.to have_many(:interviews).dependent(:restrict_with_error) }
    it { is_expected.to have_many(:position_drafts).dependent(:destroy) }
    it { is_expected.to have_many(:position_managers).dependent(:destroy) }
    it { is_expected.to have_many(:submissions).dependent(:restrict_with_error) }
    it { is_expected.to have_many(:managed_positions) }
  end

  describe 'validations' do
    subject { build(:user) }

    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to allow_value('test@email.com').for(:email) }
    it { is_expected.not_to allow_value('not an email').for(:email).with_message('is not a valid email') }
    it { is_expected.to validate_presence_of(:entra_uid) }
    it { is_expected.to validate_uniqueness_of(:entra_uid) }
    it { is_expected.to validate_presence_of(:first_name) }
    it { is_expected.to validate_presence_of(:last_name) }
  end

  describe '#name' do
    subject(:call) { user.name }

    let(:user) { build(:user) }

    it { is_expected.to eq("#{user.first_name} #{user.last_name}") }
  end
end
