# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'editing the application for a position' do
  let(:position) { create(:position, name: 'Operator') }
  let(:current_user) { create(:user, :admin) }

  before do
    create(:question, position:, number: 2, prompt: 'When?', data_type: 'date')
    create(:question, position:, number: 1, prompt: 'Why?')
    visit edit_position_path(position)
  end

  it 'shows the questions in order' do
    expect(page.all(:field, 'Prompt').map(&:value)).to eq(['Why?', 'When?'])
  end

  it 'publishes changes after a preview' do
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    uncheck 'Accepting applications'
    click_button 'Save'
    click_button 'Publish'
    expect(position.reload).to have_attributes(active: false)
      .and(have_attributes(questions: contain_exactly(have_attributes(prompt: 'Why not?'),
                                                      have_attributes(prompt: 'When?'))))
  end

  it 'leaves the position alone when saving a draft' do
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    click_button 'Save draft'
    expect(position.reload.questions.map(&:prompt)).to contain_exactly('Why?', 'When?')
  end

  it 'shows your draft when you come back' do
    fill_in 'Name', with: 'Dispatcher'
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    click_button 'Save draft'
    visit edit_position_path(position)
    expect(page).to have_field('Name', with: 'Dispatcher').and(have_field('Prompt', with: 'Why not?'))
  end

  it 'goes back to the live application on reset' do
    fill_in 'Name', with: 'Dispatcher'
    click_button 'Save draft'
    click_button 'Reset'
    expect(page).to have_field('Name', with: 'Operator')
  end

  it 'saves the managers on their own' do
    manager = create(:position_manager, position:).user
    visit edit_position_path(position)
    unselect manager.name, from: 'Managers'
    click_button 'Save managers'
    expect(position.reload.managers).to be_empty
  end

  it 'keeps the question changes when the draft does not save' do
    fill_in 'Name', with: ''
    fill_in 'Prompt', currently_with: 'Why?', with: 'Why not?'
    click_button 'Save'
    expect(page.all(:field, 'Prompt').map(&:value)).to eq(['Why not?', 'When?'])
  end
end
