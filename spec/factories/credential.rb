# frozen_string_literal: true

Factory.define(:credential) do |f|
  f.provider "github"
  f.sequence(:uid) {|n| "uid%010d" % n }
  f.association(:user)
end
