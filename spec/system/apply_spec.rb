# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Applying for a position' do
  let(:current_user) { create(:user) }
  let(:position) { create(:position, unavailability_enabled: true, resume_upload_enabled: true) }

  before do
    create(:question, position:, number: 1, prompt: 'Why us?', required: true)
    create(:question, position:, number: 2, prompt: 'Can you drive?', data_type: 'yes/no', required: true)
    visit root_path
    click_on position.name
  end

  context 'with everything filled in' do
    before do
      fill_in 'Why us?', with: 'I like buses'
      choose 'Yes'
      select 'Multiracial'
      select 'Female'
      attach_file 'Resume', Rails.root.join('README.md')
      click_on 'Submit application'
    end

    it 'says the application was submitted' do
      expect(page).to have_text('Successfully submitted application')
    end

    it 'saves the EEO data' do
      expect(Submission.last).to have_attributes(ethnicity: 'Multiracial', gender: 'Female')
    end
  end

  context 'with a required answer missing' do
    let(:checkbox) { 'submission_unavailability_attributes_monday_7am' }

    before do
      choose 'Yes'
      check checkbox
      click_on 'Submit application'
    end

    it 'says what is missing' do
      expect(page).to have_text('"Why us?" must be answered')
    end

    it 'keeps the answers' do
      expect(page).to have_checked_field('Yes').and have_checked_field(checkbox)
    end
  end
end
