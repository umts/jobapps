# frozen_string_literal: true

require 'rails_helper'

describe 'viewing the manager dashboard' do
  let!(:mine) { create(:position, name: 'Operator') }
  let!(:theirs) { create(:position, name: 'Dispatcher') }

  context 'when logged in as a manager' do
    before do
      when_current_user_is create(:position_manager, position: mine).user
      visit manager_dashboard_path
    end

    it 'lists the positions they manage' do
      expect(page).to have_link('Operator', href: position_path(mine))
    end

    it 'does not list other positions' do
      expect(page).to have_no_link('Dispatcher')
    end

    it 'has no New position button' do
      expect(page).to have_no_link('New')
    end
  end

  context 'when logged in as an admin' do
    before do
      when_current_user_is :admin
      visit manager_dashboard_path
    end

    it 'lists every position' do
      expect(page).to have_link('Operator').and have_link('Dispatcher')
    end

    it 'has a New position button' do
      expect(page).to have_link('New', href: new_position_path)
    end
  end

  it 'redirects /positions to the dashboard' do
    when_current_user_is :admin
    visit positions_path
    expect(page).to have_current_path(manager_dashboard_path)
  end
end
