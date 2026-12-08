# frozen_string_literal: true

json.array! @users do |user|
  json.text user.name_and_email
  json.value user.id.to_s
end
