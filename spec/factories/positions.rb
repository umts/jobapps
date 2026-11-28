# frozen_string_literal: true

FactoryBot.define do
  factory :position do
    sequence(:name) { |n| "Position #{n}" }
    default_interview_location { 'Place' }

    trait :with_questions do
      after :create do |instance|
        create(:question, position: instance)
      end
    end
  end
end
