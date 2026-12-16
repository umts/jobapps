# frozen_string_literal: true

require 'rails_helper'

RSpec.describe PositionManager do
  describe 'associations' do
    it { is_expected.to belong_to(:position) }
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    subject { build(:position_manager) }

    it { is_expected.to validate_uniqueness_of(:user_id).scoped_to(:position_id) }
  end
end
