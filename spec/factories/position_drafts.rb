# frozen_string_literal: true

FactoryBot.define do
  factory :position_draft do
    position
    user

    name { Faker::Job.unique.title }
  end
end
