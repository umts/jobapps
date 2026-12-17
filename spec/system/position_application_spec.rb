# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'editing the application for a position' do
  let(:position) { create(:position) }
  let(:current_user) { create(:user, :admin) }

  before do
    create(:question, position:, number: 2, prompt: 'When?', data_type: 'date')
    create(:question, position:, number: 1, prompt: 'Why?')
    visit edit_position_path(position)
  end

  it 'shows the questions in order' do
    expect(page.all(:field, 'Prompt').map(&:value)).to eq(['Why?', 'When?'])
  end

  it 'saves changes to a question' do
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    click_button 'Save'
    expect(position.reload.questions.map(&:prompt)).to eq(['Why not?', 'When?'])
  end

  it 'keeps the question changes when the position does not save' do
    fill_in 'Name', with: ''
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    click_button 'Save'
    expect(page.all(:field, 'Prompt').map(&:value)).to eq(['Why not?', 'When?'])
  end

  it 'saves the application settings' do
    uncheck 'Accepting applications'
    check 'Allow resume uploads'
    fill_in 'Reply-to email', with: 'hiring@example.com'
    click_button 'Save'
    expect(position.reload).to have_attributes(active: false, resume_upload_enabled: true, email: 'hiring@example.com')
  end
end
