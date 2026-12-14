# frozen_string_literal: true

FactoryBot.define do
  factory :submission do
    position
    user

    data { [['prompt_1', 'Do you like cats'], %w[response_1 No]] }
  end
end
