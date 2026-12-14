# frozen_string_literal: true

FactoryBot.define do
  factory :submission do
    user
    position
    data { [['prompt_1', 'Do you like cats'], %w[response_1 No]] }
    reviewed { false }
  end

  trait :with_unavailability do
    after :create do |application|
      create(:unavailability, submission: application)
    end
  end
end
