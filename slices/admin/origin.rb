# auto_register: false
# frozen_string_literal: true

require "uri"

module Admin
  # The origin of APP_BASE_URL. The content security policy and the stylesheet link must name the
  # same origin, so both derive it here: a stylesheet the policy does not allow would not load.
  module Origin
    # Returns "scheme://host[:port]" (userinfo, path and a default port dropped), or nil when
    # there is no URL.
    def self.of(url)
      return nil if url.nil? || url.strip.empty?

      uri = begin
        URI.parse(url)
      rescue URI::InvalidURIError => e
        raise ArgumentError, "APP_BASE_URL is not an http(s) URL with a host: #{url.inspect} (#{e.message})"
      end
      raise ArgumentError, "APP_BASE_URL is not an http(s) URL with a host: #{url.inspect}" unless %w[http https].include?(uri.scheme) && uri.host

      "#{uri.scheme}://#{uri.authority}"
    end
  end
end
