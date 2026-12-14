# frozen_string_literal: true

FactoryBot.define do
  factory :interview do
    submission
    user

    location { 'Zoom' }
    scheduled { Faker::Time.forward(days: 30) }
  end
end
