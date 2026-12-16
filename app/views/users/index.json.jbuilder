# frozen_string_literal: true

json.array! @users do |user|
  json.text "#{user.name} (#{user.entra_upn})"
  json.value user.id
end
