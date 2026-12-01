# frozen_string_literal: true

Factory.define(:user) do |f|
  f.sequence(:name) {|n| "user%010d" % n }
  f.association(:user_profile)
  f.association(:user_preference)
end
