# frozen_string_literal: true

require "json"

module Admin
  # The URL of the stylesheet of the public site (Bulma and the theme). The admin function has no
  # CloudFront distribution, so the page loads it from the public site: APP_BASE_URL is the origin
  # there; without it (development, tests) the path is relative to the page.
  class Stylesheet
    # The asset manifest is missing or has no stylesheet.
    class Error < StandardError; end

    # `base_url` may carry a path or userinfo; only its origin is used (see Admin::Origin).
    def initialize(manifest_path: Hanami.app.root.join("public", "assets", "assets.json"), base_url: ENV["APP_BASE_URL"].to_s)
      @manifest_path = manifest_path
      @base_url = base_url
    end

    # The manifest is read when `url` is called, not when the component is built, so that the server
    # can boot before `hanami assets watch` has produced it. The file is small.
    def url = "#{Origin.of(@base_url)}#{path}"

    private def path
      found = begin
        JSON.parse(@manifest_path.read).dig("app.css", "url")
      rescue Errno::ENOENT, JSON::ParserError, TypeError
        nil
      end
      raise Error, "no app.css url in #{@manifest_path}; run `bundle exec hanami assets compile`" unless found

      found
    end
  end
end
