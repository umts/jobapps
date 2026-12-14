# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Interview do
  describe 'associations' do
    it { is_expected.to belong_to(:submission) }
    it { is_expected.to belong_to(:user) }
  end

  describe 'validations' do
    subject { build(:interview) }

    it { is_expected.to validate_presence_of(:location) }
    it { is_expected.to validate_presence_of(:scheduled) }
    it { is_expected.to validate_uniqueness_of(:submission_id) }
  end
end
