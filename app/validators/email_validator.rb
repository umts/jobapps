# frozen_string_literal: true

class EmailValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    return unless value.is_a?(String)
    return if URI::MailTo::EMAIL_REGEXP.match?(value)

    record.errors.add attribute, (options[:message] || I18n.t('errors.messages.is_not_a_valid_email'))
  end
end
