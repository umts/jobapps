# frozen_string_literal: true

require 'rails_helper'

describe 'choosing position managers' do
  let(:position) { create(:position) }
  let(:manager) do
    create(:position_manager, position:,
                              user: create(:user, first_name: 'Jane', last_name: 'Doe', email: 'jdoe@example.com')).user
  end

  context 'when logged in as an admin' do
    before do
      manager
      when_current_user_is :admin
      visit edit_position_path(position)
    end

    it 'shows the current managers' do
      expect(page).to have_select('Managers', selected: 'Jane Doe, jdoe@example.com')
    end

    it 'removes a manager' do
      unselect 'Jane Doe, jdoe@example.com', from: 'Managers'
      click_button 'Save'
      expect(position.reload.managers).to be_empty
    end
  end

  context 'when logged in as a manager of the position' do
    before do
      when_current_user_is manager
      visit edit_position_path(position)
    end

    it 'does not show the managers' do
      expect(page).to have_no_select('Managers')
    end
  end
end
