# frozen_string_literal: true

# Built through the user factory, which creates every user with its preferences.
Factory.define(:user_preference) do |f|
  f.timezone "UTC"
end
