# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Viewing submissions' do
  let(:position) { create(:position) }
  let!(:submission) { create(:submission, position:, data: [['Why us?', 'I like buses', 'text', 1]]) }

  context 'when logged in as a manager of the position' do
    let(:current_user) { create(:position_manager, position:).user }

    it 'can be reached from the position' do
      visit position_path(position)
      click_on 'Applications'
      click_on submission.user.name
      expect(page).to have_text('I like buses')
    end
  end

  context 'when logged in as the applicant' do
    let(:current_user) { submission.user }

    it 'can be reached from the apply page' do
      visit root_path
      click_on position.name
      expect(page).to have_text('I like buses')
    end
  end
end
