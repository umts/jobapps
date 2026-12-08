# frozen_string_literal: true

class MergeApplicationTemplatesIntoPositions < ActiveRecord::Migration[8.1]
  class Position < ActiveRecord::Base
  end

  class ApplicationTemplate < ActiveRecord::Base
  end

  class PositionDraft < ActiveRecord::Base
  end

  class Question < ActiveRecord::Base
  end

  TEMPLATE_COLUMNS = %w[active eeo_enabled email unavailability_enabled resume_upload_enabled].freeze
  DRAFT_COLUMNS = %w[name default_interview_location not_hiring_text active eeo_enabled unavailability_enabled
                     resume_upload_enabled].freeze

  def change
    change_table :positions, bulk: true do |t|
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true
      t.string :email
      t.boolean :unavailability_enabled, default: false
      t.boolean :resume_upload_enabled, default: false
    end

    rename_table :application_drafts, :position_drafts
    add_reference :position_drafts, :position, type: :integer, foreign_key: true
    change_table :position_drafts, bulk: true do |t|
      t.string :name
      t.string :default_interview_location
      t.string :not_hiring_text
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true
      t.boolean :unavailability_enabled, default: false
      t.boolean :resume_upload_enabled, default: false
    end
    change_column_null :position_drafts, :application_template_id, true

    add_reference :questions, :position, type: :integer, index: false
    rename_column :questions, :application_draft_id, :position_draft_id

    reversible do |dir|
      dir.up { copy_templates_to_positions }
      dir.down { copy_positions_to_templates }
    end

    change_column_null :position_drafts, :position_id, false
    change_column_null :position_drafts, :name, false
    add_index :position_drafts, %i[user_id position_id], unique: true
    remove_index :position_drafts, %i[user_id application_template_id],
                 unique: true, name: 'index_application_drafts_on_user_id_and_application_template_id'
    remove_reference :position_drafts, :application_template, type: :integer, index: true, foreign_key: true, after: :id

    add_index :questions, %i[position_id number], unique: true
    add_foreign_key :questions, :positions
    remove_foreign_key :questions, :application_templates
    remove_index :questions, %i[application_template_id number], unique: true
    remove_column :questions, :application_template_id, :integer, after: :updated_at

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

  private

  def copy_templates_to_positions
    Position.update_all active: false
    ApplicationTemplate.find_each do |template|
      position = Position.find template.position_id
      position.update_columns template.slice(*TEMPLATE_COLUMNS)
      Question.where(application_template_id: template.id).update_all position_id: position.id
      PositionDraft.where(application_template_id: template.id)
                   .update_all position.slice(*DRAFT_COLUMNS).merge(position_id: position.id)
    end
  end

  def copy_positions_to_templates
    Position.find_each do |position|
      template = ApplicationTemplate.create! position.slice(*TEMPLATE_COLUMNS).merge(position_id: position.id)
      Question.where(position_id: position.id).update_all application_template_id: template.id
      PositionDraft.where(position_id: position.id).update_all application_template_id: template.id
    end
  end
end
