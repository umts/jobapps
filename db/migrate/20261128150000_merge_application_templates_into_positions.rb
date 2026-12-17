# frozen_string_literal: true

class MergeApplicationTemplatesIntoPositions < ActiveRecord::Migration[8.1]
  class ApplicationTemplate < ActiveRecord::Base
  end

  class Position < ActiveRecord::Base
  end

  class PositionDraft < ActiveRecord::Base
  end

  class Question < ActiveRecord::Base
  end

  TEMPLATE_COLUMNS = %w[active eeo_enabled email unavailability_enabled resume_upload_enabled slug].freeze
  DRAFT_COLUMNS = %w[name default_interview_location not_hiring_text active eeo_enabled unavailability_enabled
                     resume_upload_enabled].freeze

  def change
    change_table :positions, bulk: true do |t|
      t.string :slug, index: { unique: true } # null: false
      t.string :email
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true, null: false
      t.boolean :unavailability_enabled, default: false, null: false
      t.boolean :resume_upload_enabled, default: false, null: false
    end

    rename_table :application_drafts, :position_drafts
    change_table :position_drafts, bulk: true do |t|
      t.string :name # null: false
      t.string :default_interview_location
      t.string :not_hiring_text
      t.boolean :active, default: true, null: false
      t.boolean :eeo_enabled, default: true, null: false
      t.boolean :unavailability_enabled, default: false, null: false
      t.boolean :resume_upload_enabled, default: false, null: false
      t.references :position, type: :integer, foreign_key: true # null: false
      t.index :user_id
      t.index %i[user_id position_id], unique: true
      t.change_null :application_template_id, true
    end

    change_table :questions, bulk: true do |t|
      t.references :position, type: :integer, foreign_key: true
      t.index %i[position_id number], unique: true
      t.rename :application_draft_id, :position_draft_id
      t.index :position_draft_id
    end

    reversible do |dir|
      dir.up do
        Position.update_all active: false
        ApplicationTemplate.find_each do |template|
          position = Position.find template.position_id
          position.update_columns template.slice(*TEMPLATE_COLUMNS)
                                          .merge(email: template.email.presence, slug: template.slug.presence).compact
          Question.where(application_template_id: template.id).update_all position_id: position.id
          PositionDraft.where(application_template_id: template.id)
                       .update_all position.slice(*DRAFT_COLUMNS).compact.merge(position_id: position.id)
        end
        Position.where(slug: nil).find_each do |position|
          slug = position.name.parameterize
          slug = [slug.presence, SecureRandom.uuid].compact.join('-') if slug.blank? || Position.exists?(slug:)
          position.update_columns(slug:)
        end
      end

      dir.down do
        Position.find_each do |position|
          template = ApplicationTemplate.create! position.slice(*TEMPLATE_COLUMNS).merge(position_id: position.id)
          Question.where(position_id: position.id).update_all application_template_id: template.id
          PositionDraft.where(position_id: position.id).update_all application_template_id: template.id
        end
      end
    end

    change_table :positions, bulk: true do |t|
      t.change_null :slug, false
    end

    change_table :position_drafts, bulk: true do |t|
      t.change_null :name, false
      t.change_null :position_id, false
      t.remove_index %i[user_id application_template_id],
                     unique: true,
                     name: 'index_application_drafts_on_user_id_and_application_template_id'
      t.remove_references :application_template, type: :integer, index: true, foreign_key: true, after: :id
    end

    change_table :questions, bulk: true do |t|
      t.remove_foreign_key :application_templates
      t.remove_index %i[application_template_id number], unique: true
      t.remove_references :application_template, type: :integer, index: false, after: :updated_at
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
