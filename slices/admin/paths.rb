# auto_register: false
# frozen_string_literal: true

require "erb"
require "uri"

module Admin
  # The URLs of the admin pages. The slice is mounted under Slice::MOUNT_PATH, and redirects and
  # links need the whole path.
  module Paths
    def self.users(**query) = build("/users", query)

    def self.user(name) = build("/users/#{ERB::Util.url_encode(name)}")

    def self.build(path, query={})
      pairs = query.reject {|_key, value| value.nil? || value.to_s.empty? }
      suffix = pairs.empty? ? "" : "?#{URI.encode_www_form(pairs)}"
      "#{Slice::MOUNT_PATH}#{path}#{suffix}"
    end
    private_class_method :build
  end
end
