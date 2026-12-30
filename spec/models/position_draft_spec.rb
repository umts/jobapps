# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PositionDraft do
  describe 'associations' do
    it { is_expected.to belong_to(:position) }
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:questions).dependent(:destroy) }
  end

  describe 'validations' do
    subject { build(:position_draft) }

    it { is_expected.to validate_presence_of(:name) }
    it { is_expected.to validate_uniqueness_of(:position_id).scoped_to(:user_id) }
    it { is_expected.to allow_value('test@email.com').for(:email) }
    it { is_expected.not_to allow_value('not an email').for(:email).with_message('is not a valid email') }
  end

  describe 'normalizations' do
    it { is_expected.to normalize(:email).from('').to(nil) }
  end

  describe '#position_attributes' do
    subject(:draft) { build(:position_draft, name: 'Dispatcher', active: false) }

    it 'has the settings to copy to the position' do
      expect(draft.position_attributes).to include('name' => 'Dispatcher', 'active' => false)
    end

    it 'leaves out the draft ids and timestamps' do
      expect(draft.position_attributes.keys).not_to include('id', 'position_id', 'user_id', 'created_at', 'updated_at')
    end
  end
end
