# frozen_string_literal: true

exit unless Rails.env.development?

position = FactoryBot.create(:position)

FactoryBot.create(:user, admin: true)
FactoryBot.create(:user, managed_positions: [position])
FactoryBot.create(:user)
