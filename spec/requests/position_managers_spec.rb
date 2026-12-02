# frozen_string_literal: true

require 'rails_helper'

# Managers are picked on the position form
describe 'Position managers' do
  let(:position) { create(:position) }
  let(:manager) { create(:position_manager, position:).user }
  let(:new_manager) { create(:user) }

  describe 'POST /positions' do
    subject(:submit) do
      post '/positions', params: { position: { name: 'Operator', selected_manager_ids: [new_manager.id] } }
      response
    end

    before { when_current_user_is :admin }

    it 'creates the position with those managers' do
      submit
      expect(Position.find_by(name: 'Operator').managers).to contain_exactly(new_manager)
    end
  end

  describe 'PATCH /positions/:id' do
    subject(:submit) do
      patch "/positions/#{position.id}", params: { position: attributes }
      response
    end

    let(:attributes) { { name: 'Operator', selected_manager_ids: [manager.id, new_manager.id] } }

    context 'when logged in as a manager of a different position' do
      before { when_current_user_is create(:position_manager).user }

      it 'does not change the managers' do
        manager
        expect { submit }.not_to(change { position.reload.managers.to_a })
      end
    end

    context 'when logged in as a manager of the position' do
      before { when_current_user_is manager }

      it 'adds the new managers' do
        submit
        expect(position.reload.managers).to contain_exactly(manager, new_manager)
      end

      it 'keeps the email settings of managers who stay' do
        submit
        expect(position.position_managers.find_by(user: manager).email).to be(false)
      end

      it 'gives new managers the default email setting' do
        submit
        expect(position.position_managers.find_by(user: new_manager).email).to be(true)
      end

      context 'when removing a manager' do
        let(:attributes) { { selected_manager_ids: [manager.id] } }

        before { create(:position_manager, position:, user: new_manager) }

        it 'removes them' do
          submit
          expect(position.reload.managers).to contain_exactly(manager)
        end
      end

      context 'when removing every manager' do
        let(:attributes) { { selected_manager_ids: [''] } }

        it 'removes them' do
          submit
          expect(position.reload.managers).to be_empty
        end
      end

      context 'without managers' do
        let(:attributes) { { name: 'Operator' } }

        it 'leaves the managers alone' do
          submit
          expect(position.reload.managers).to contain_exactly(manager)
        end
      end

      context 'with invalid attributes' do
        let(:attributes) { { name: '', selected_manager_ids: [new_manager.id] } }

        it 'does not change the managers' do
          expect { submit }.not_to(change { position.reload.managers.to_a })
        end
      end
    end
  end
end
