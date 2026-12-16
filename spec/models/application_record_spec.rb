# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApplicationRecord do
  describe '.fuzzy_match' do
    subject(:call) { User.fuzzy_match(query, :first_name, :last_name, :email) }

    let!(:jane) { create(:user, first_name: 'Jane', last_name: 'Doe', email: 'jdoe@example.com') }
    let!(:john) { create(:user, first_name: 'John', last_name: 'Smith', email: 'jsmith@example.com') }

    context 'with a blank query' do
      let(:query) { '' }

      it { is_expected.to contain_exactly(jane, john) }
    end

    context 'with part of a column' do
      let(:query) { 'smi' }

      it { is_expected.to contain_exactly(john) }
    end

    context 'with terms that match different columns' do
      let(:query) { 'doe jane' }

      it { is_expected.to contain_exactly(jane) }
    end

    context 'with a term that matches nothing' do
      let(:query) { 'jane smith' }

      it { is_expected.to be_empty }
    end
  end
end
