# frozen_string_literal: true

class RenameApplicationSubmissionsSubmissions < ActiveRecord::Migration[8.1]
  def change
    rename_table :application_submissions, :submissions
    rename_column :interviews, :application_submission_id, :submission_id
    rename_column :unavailabilities, :application_submission_id, :submission_id
  end
end
