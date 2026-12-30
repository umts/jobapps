# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Submissions' do
  include ActiveJob::TestHelper

  let(:position) { create(:position) }
  let(:current_user) { create(:user) }

  describe 'GET /positions/:slug/submissions/new' do
    subject(:call) { get "/positions/#{position.slug}/submissions/new" }

    it 'responds successfully' do
      call
      expect(response).to be_successful
    end

    context 'with a question of every type' do
      before do
        Question::DATA_TYPES.each.with_index(1).reverse_each do |data_type, number|
          create(:question, position:, number:, data_type:, required: true, prompt: "The *#{data_type}* prompt")
        end
      end

      it 'shows the prompts in order' do
        call
        prompts = response.parsed_body.text.scan(%r{The \*?([a-z\-/]+)\*? prompt}).flatten
        expect(prompts).to eq(Question::DATA_TYPES)
      end

      it 'uses an input that fits each type' do
        call
        inputs = response.parsed_body.css('[name^="submission[responses]"][required]')
        expect(inputs.map { |input| input['type'] || input.name }).to eq(%w[text number radio radio date textarea tel])
      end

      it 'renders explanations as markdown' do
        call
        expect(response.body).to include('The <em>explanation</em> prompt')
      end
    end

    context 'with HTML in an explanation' do
      before { create(:question, position:, data_type: 'explanation', prompt: '<img src="x"> [link](javascript:x)') }

      it 'leaves out the tag and the unsafe link' do
        call
        expect(response.parsed_body.css('#submission-form').css('img, a')).to be_empty
      end
    end

    context 'when the position does not ask for the optional sections' do
      let(:position) { create(:position, eeo_enabled: false) }

      it 'does not show them' do
        call
        expect(response.body).not_to include('Equal Employment', 'Unavailability', 'Resume')
      end
    end

    context 'when the position is not accepting applications' do
      let(:position) { create(:position, active: false, not_hiring_text: 'Check back in the spring') }

      it 'shows the not hiring text' do
        call
        expect(response.body).to include('Check back in the spring')
      end

      it 'does not show the form' do
        call
        expect(response.parsed_body.css('#submission-form')).to be_empty
      end
    end

    context 'when the position is not accepting applications and has no not hiring text' do
      let(:position) { create(:position, active: false) }

      it 'shows the default text' do
        call
        expect(response.parsed_body.text).to include("We are not currently hiring for #{position.name}.")
      end
    end

    context 'when not logged in' do
      let(:current_user) { nil }

      it 'responds with an unauthorized status' do
        call
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end

  describe 'POST /positions/:slug/submissions' do
    subject(:submit) { post "/positions/#{position.slug}/submissions", params: { submission: attributes } }

    let!(:question) { create(:question, position:, number: 2, prompt: 'Why us?', required: true) }
    let(:responses) { { question.id => 'I like buses' } }
    let(:attributes) { { user_attributes: { email: 'new@example.com' }, responses: } }

    before { create(:question, position:, number: 1, data_type: 'heading', prompt: 'About you', required: true) }

    it 'creates a submission for the current user' do
      expect { submit }.to change { current_user.submissions.where(position:).count }.by(1)
    end

    it 'stores the prompt, response, type and id of each question' do
      submit
      heading = position.questions.find_by(data_type: 'heading')
      expect(Submission.last.data).to eq([['About you', nil, 'heading', heading.id],
                                          ['Why us?', 'I like buses', 'text', question.id]])
    end

    it "updates the applicant's email" do
      submit
      expect(current_user.reload.email).to eq('new@example.com')
    end

    it 'redirects to the apply page' do
      submit
      expect(response).to redirect_to(root_path)
    end

    it 'emails the managers about the submission' do
      manager = create(:position_manager, position:, email: true).user
      perform_enqueued_jobs { submit }
      expect(ActionMailer::Base.deliveries.last)
        .to have_attributes(to: [manager.email], body: a_string_including(current_user.name))
    end

    context 'when setting attributes that are not on the form' do
      let(:attributes) { super().deep_merge(user_attributes: { admin: true }, staff_note: 'Hire me', reviewed: true) }

      it 'ignores the submission attributes' do
        submit
        expect(Submission.last).to have_attributes(staff_note: nil, reviewed: false)
      end

      it 'ignores the user attributes' do
        submit
        expect(current_user.reload).not_to be_admin
      end
    end

    shared_examples 'a rejected submission' do |message|
      it 'does not create a submission' do
        expect { submit }.not_to change(Submission, :count)
      end

      it "does not update the applicant's email" do
        expect { submit }.not_to(change { current_user.reload.email })
      end

      it 'does not email the managers' do
        expect { submit }.not_to have_enqueued_mail
      end

      it 'responds with an unprocessable content status' do
        submit
        expect(response).to have_http_status(:unprocessable_content)
      end

      it 'explains what is wrong' do
        submit
        expect(response.parsed_body.text).to include(message)
      end
    end

    context 'with a required question left blank' do
      let(:responses) { { question.id => ' ', create(:question, position:, number: 3).id => 'Kept answer' } }

      it_behaves_like 'a rejected submission', '"Why us?" must be answered'

      it 'keeps the other answers' do
        submit
        expect(response.body).to include('Kept answer')
      end
    end

    context 'with no responses at all' do
      let(:attributes) { { user_attributes: { email: 'new@example.com' } } }

      it_behaves_like 'a rejected submission', '"Why us?" must be answered'
    end

    context 'when nothing on the form needs an answer' do
      let(:question) { create(:question, position:, number: 2, data_type: 'yes/no', prompt: 'Can you drive?') }
      let(:attributes) { { user_attributes: { email: 'new@example.com' } } }

      it 'stores the question without a response' do
        submit
        expect(Submission.last.data).to include(['Can you drive?', nil, 'yes/no', question.id])
      end
    end

    context 'with an invalid email' do
      let(:attributes) { { user_attributes: { email: 'nope' }, responses: } }

      it_behaves_like 'a rejected submission', 'is not a valid email'
    end

    context 'when the questions were replaced after the form was loaded' do
      let(:responses) { { 0 => 'An answer to a question that is gone' } }

      it_behaves_like 'a rejected submission', 'questions have changed'

      it 'does not also say the questions are unanswered' do
        submit
        expect(response.parsed_body.text).not_to include('must be answered')
      end
    end

    context 'when the position is not accepting applications' do
      let(:position) { create(:position, active: false) }

      it_behaves_like 'a rejected submission', 'not currently accepting applications'
    end

    context 'when the position asks for unavailability' do
      let(:position) { create(:position, unavailability_enabled: true) }
      let(:attributes) { super().merge(unavailability_attributes: { monday: %w[7AM 8AM], friday: %w[5PM] }) }

      it 'saves the unavailability' do
        submit
        expect(Submission.last.unavailability)
          .to have_attributes(monday: %w[7AM 8AM], friday: %w[5PM], sunday: [])
      end
    end

    context 'when the position asks for unavailability and nothing is checked' do
      let(:position) { create(:position, unavailability_enabled: true) }

      it 'saves an empty unavailability' do
        submit
        expect(Submission.last.unavailability).to have_attributes(monday: [], friday: [])
      end
    end

    context 'when a submission with unavailability is rejected' do
      let(:position) { create(:position, unavailability_enabled: true) }
      let(:attributes) { { responses: {}, unavailability_attributes: { monday: %w[7AM 8AM], friday: %w[5PM] } } }

      it 'keeps the checked times' do
        submit
        checked = response.parsed_body.css('input[type=checkbox][checked]').pluck('value')
        expect(checked).to eq(%w[7AM 8AM 5PM])
      end
    end

    context 'when the position asks for EEO data' do
      let(:position) { create(:position, eeo_enabled: true) }
      let(:attributes) { super().merge(ethnicity: 'Multiracial', gender: 'Female') }

      it 'saves the EEO data' do
        submit
        expect(Submission.last).to have_attributes(ethnicity: 'Multiracial', gender: 'Female')
      end
    end

    context 'when the position asks for a resume' do
      let(:position) { create(:position, resume_upload_enabled: true) }

      it_behaves_like 'a rejected submission', "Resume can't be blank"
    end

    context 'when the position asks for a resume and one is uploaded' do
      let(:position) { create(:position, resume_upload_enabled: true) }
      let(:attributes) { super().merge(resume: fixture_file_upload(Rails.root.join('README.md'))) }

      it 'attaches the resume' do
        submit
        expect(Submission.last.resume.filename.to_s).to eq('README.md')
      end
    end

    context 'when the position does not ask for the optional sections' do
      let(:position) { create(:position, eeo_enabled: false) }
      let(:attributes) do
        super().merge(ethnicity: 'Multiracial', gender: 'Female', unavailability_attributes: { monday: %w[7AM] },
                      resume: fixture_file_upload(Rails.root.join('README.md')))
      end

      it 'ignores the EEO data' do
        submit
        expect(Submission.last).to have_attributes(ethnicity: nil, gender: nil)
      end

      it 'ignores the resume' do
        submit
        expect(Submission.last.resume).not_to be_attached
      end

      it 'ignores the unavailability' do
        submit
        expect(Submission.last.unavailability).to be_nil
      end
    end

    context 'when not logged in' do
      let(:current_user) { nil }

      it 'does not create a submission' do
        expect { submit }.not_to change(Submission, :count)
      end

      it 'responds with an unauthorized status' do
        submit
        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
