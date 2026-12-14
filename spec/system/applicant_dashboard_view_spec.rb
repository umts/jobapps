# frozen_string_literal: true

require 'rails_helper'

describe 'viewing the applicant dashboard' do
  let!(:position) { create(:position, name: 'Operator') }
  let(:user) { create(:user) }

  before { when_current_user_is user }

  it 'lists available positions' do
    visit applicant_dashboard_path
    expect(page).to have_text('Operator')
  end

  it 'offers to start an application' do
    visit applicant_dashboard_path
    expect(page).to have_link('Start application', href: '#')
  end

  it 'offers to view an existing application' do
    create(:application_submission, user:, position:)
    visit applicant_dashboard_path
    expect(page).to have_link('View your application', href: '#')
  end
end