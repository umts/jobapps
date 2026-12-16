# frozen_string_literal: true

FactoryBot.define do
  factory :question do
    position

    data_type { 'text' }
    sequence :number
    prompt { Faker::Lorem.question }
  end
end
