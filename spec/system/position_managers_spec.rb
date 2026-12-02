# frozen_string_literal: true

require 'rails_helper'

describe 'choosing position managers' do
  let(:position) { create(:position) }
  let(:manager) { create(:user, first_name: 'Max', last_name: 'Manager', email: 'max@example.com') }
  let(:jane) { create(:user, first_name: 'Jane', last_name: 'Doe', email: 'jdoe@example.com') }

  before do
    create(:position_manager, position:, user: manager)
    create(:position_manager, position:, user: jane)
    when_current_user_is manager
    visit edit_position_path(position)
  end

  it 'shows the current managers' do
    expect(page).to have_select('Managers', selected: ['Jane Doe, jdoe@example.com', 'Max Manager, max@example.com'])
  end

  it 'removes a manager' do
    unselect 'Jane Doe, jdoe@example.com', from: 'Managers'
    click_button 'Save'
    expect(position.reload.managers).to contain_exactly(manager)
  end

  it 'keeps your changes to the managers when the position does not save' do
    unselect 'Jane Doe, jdoe@example.com', from: 'Managers'
    fill_in 'Name', with: ''
    click_button 'Save'
    expect(page).to have_select('Managers', selected: ['Max Manager, max@example.com'])
  end
end
