# frozen_string_literal: true

require 'rails_helper'

RSpec.describe SubmissionsMailer do
  describe '#received' do
    subject(:mail) { described_class.with(submission:).received }

    let(:submission) { create(:submission) }

    context 'when there are no emailable position managers' do
      it 'does not send anything' do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end

    context 'when there are emailable position managers' do
      let!(:managers) { create_list(:position_manager, 2, position: submission.position, email: true).collect(&:user) }

      before { create(:position_manager, position: submission.position, email: false) }

      it 'is sent to all position managers who have email notifications enabled' do
        expect(mail.to).to match_array(managers.collect(&:email))
      end

      it 'mentions the position in the subject' do
        expect(mail.subject).to include(submission.position.name)
      end

      it 'mentions the position and applicant in the body' do
        expect(mail.body.encoded).to include(submission.position.name, submission.user.name)
      end

      it 'links to the submission' do
        expect(mail.body.encoded).to include(%(href="http://example.com/submissions/#{submission.id}"))
      end
    end
  end

  describe '#saved' do
    subject(:mail) { described_class.with(submission:).saved }

    let(:position) { create(:position, email: 'manager@example.com') }
    let(:submission) { create(:submission, position:, note_for_later: 'Some note for later') }

    it 'is sent to the applicant' do
      expect(mail.to).to eq([submission.user.email])
    end

    it 'uses the position email as the reply-to address' do
      expect(mail.reply_to).to eq([position.email])
    end

    it 'mentions the position in the subject' do
      expect(mail.subject).to include(position.name)
    end

    it 'is addressed to the applicant' do
      expect(mail.body.encoded).to include("#{submission.user.first_name},", 'Best,', 'UMass Transit Services')
    end

    it 'includes the note for later in the body' do
      expect(mail.body.encoded).to include(submission.note_for_later)
    end

    it 'links to the submission' do
      expect(mail.body.encoded).to include(%(href="http://example.com/submissions/#{submission.id}"))
    end
  end

  describe '#moved' do
    subject(:mail) { described_class.with(position:, submissions:).moved }

    let(:position) { create(:position) }
    let(:submissions) { create_list(:submission, 2, position:, note_for_later: 'Some note for later') }

    context 'when there are no emailable position managers' do
      it 'does not send anything' do
        expect(mail.message).to be_a(ActionMailer::Base::NullMail)
      end
    end

    context 'when there are emailable position managers' do
      let!(:managers) { create_list(:position_manager, 2, position:, email: true).collect(&:user) }

      before { create(:position_manager, position:, email: false) }

      it 'is sent to all position managers who have email notifications enabled' do
        expect(mail.to).to match_array(managers.collect(&:email))
      end

      it 'mentions the position in the subject' do
        expect(mail.subject).to include(position.name)
      end

      it 'mentions the position in the body' do
        expect(mail.body.encoded).to include(position.name)
      end

      it 'includes submission details in the body' do
        details = submissions.map do |submission|
          [submission.user.name, I18n.l(submission.created_at.to_date), submission.note_for_later]
        end
        expect(mail.body.encoded).to include(*details.flatten)
      end

      it 'links to each submission' do
        links = submissions.map { |submission| %(href="http://example.com/submissions/#{submission.id}") }
        expect(mail.body.encoded).to include(*links)
      end
    end
  end

  describe '#denied' do
    subject(:mail) { described_class.with(submission:).denied }

    let(:position) { create(:position, email: 'manager@example.com') }
    let(:submission) { create(:submission, position:) }

    it 'is sent to the applicant' do
      expect(mail.to).to eq([submission.user.email])
    end

    it 'uses the position email as the reply-to address' do
      expect(mail.reply_to).to eq([position.email])
    end

    it 'mentions the position in the subject' do
      expect(mail.subject).to include(position.name)
    end

    it 'is addressed to the applicant' do
      expect(mail.body.encoded).to include("#{submission.user.first_name},", 'Best,', 'UMass Transit Services')
    end

    it 'links to the submission' do
      expect(mail.body.encoded).to include(%(href="http://example.com/submissions/#{submission.id}"))
    end

    context 'when a rejection message is provided' do
      let(:submission) { create(:submission, position:, rejection_message: 'Some rejection message') }

      it 'includes the rejection message in the body' do
        expect(mail.body.encoded).to include(submission.rejection_message)
      end
    end
  end
end
