# frozen_string_literal: true

class MergeApplicationTemplatesIntoPositions < ActiveRecord::Migration[8.1]
  def change
    change_table :positions, bulk: true do |t|
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true
      t.string :email
      t.boolean :unavailability_enabled, default: false
      t.boolean :resume_upload_enabled, default: false
    end

    create_table :position_drafts do |t|
      t.references :position, null: false, foreign_key: true, type: :integer
      t.references :user, null: false, foreign_key: true, type: :integer
      t.string :name, null: false
      t.string :default_interview_location
      t.string :not_hiring_text
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true
      t.string :email
      t.boolean :unavailability_enabled, default: false
      t.boolean :resume_upload_enabled, default: false
      t.timestamps
      t.index %i[user_id position_id], unique: true
    end

    add_reference :questions, :position, type: :integer, index: false
    add_reference :questions, :position_draft, index: false
    add_index :questions, %i[position_id number], unique: true
    add_index :questions, %i[position_draft_id number], unique: true
    add_foreign_key :questions, :positions
    add_foreign_key :questions, :position_drafts

    remove_foreign_key :questions, :application_drafts
    remove_foreign_key :questions, :application_templates
    remove_index :questions, %i[application_draft_id number], unique: true
    remove_index :questions, %i[application_template_id number], unique: true
    remove_column :questions, :application_draft_id, :integer
    remove_column :questions, :application_template_id, :integer

    drop_table :application_drafts, id: :integer do |t|
      t.references :application_template, null: false, foreign_key: true, type: :integer
      t.datetime :created_at, precision: nil
      t.datetime :updated_at, precision: nil
      t.references :user, null: false, foreign_key: true, type: :integer, index: false
      t.string :email
      t.index %i[user_id application_template_id], unique: true,
                                                   name: 'index_application_drafts_on_user_id_and_application_template_id'
    end

    drop_table :application_templates, id: :integer do |t|
      t.datetime :created_at, precision: nil
      t.datetime :updated_at, precision: nil
      t.references :position, null: false, foreign_key: true, type: :integer, index: { unique: true }
      t.boolean :active, default: true, null: false
      t.string :slug
      t.boolean :eeo_enabled, default: true
      t.string :email
      t.boolean :unavailability_enabled, default: false
      t.boolean :resume_upload_enabled, default: false
    end
  end
end
