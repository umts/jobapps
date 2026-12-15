# frozen_string_literal: true

FactoryBot.define do
  factory :position do
    name { Faker::Job.unique.title }
  end
end
