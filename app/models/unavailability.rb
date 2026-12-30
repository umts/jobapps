# frozen_string_literal: true

class Unavailability < ApplicationRecord
  HOURS = %w[7AM 8AM 9AM 10AM 11AM 12PM 1PM 2PM 3PM 4PM 5PM 6PM 7PM 8PM].freeze
  DAYS = Date::DAYNAMES.map { |day_name| day_name.downcase.to_sym }.freeze

  belongs_to :submission

  DAYS.each { |day_name| serialize day_name, type: Array, coder: YAML }
end
