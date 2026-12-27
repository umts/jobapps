# frozen_string_literal: true

class DropUserFromInterview < ActiveRecord::Migration[8.1]
  def change
    remove_reference :interviews, :user, type: :integer, foreign_key: true, null: false, after: :updated_at
  end
end
