# frozen_string_literal: true

class AddUniqueNameIndexToPositions < ActiveRecord::Migration[8.1]
  def change
    add_index :positions, :name, unique: true
  end
end
