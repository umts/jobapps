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
  end
end
