# frozen_string_literal: true

require "aws-sigv4"
require "rack"
require "uri"

require_relative "credentials"
require_relative "transport"

module AdminProxy
  # Signs the request of the browser with SigV4 and sends it to the Function URL.
  #
  # Only a short list of request headers is passed on. The application takes the operator from
  # `x-amzn-request-context`, so whatever the browser puts in that header, or in Authorization,
  # must not get through.
  class Forwarder
    METHODS = %w[GET HEAD POST PUT PATCH DELETE].freeze
    REQUEST_HEADERS = {
      "HTTP_ACCEPT" => "accept",
      "HTTP_ACCEPT_LANGUAGE" => "accept-language",
      "CONTENT_TYPE" => "content-type",
      "HTTP_IF_NONE_MATCH" => "if-none-match",
      "HTTP_SEC_FETCH_SITE" => "sec-fetch-site",
      "HTTP_USER_AGENT" => "user-agent"
    }.freeze
    # Not copied from the response: Net::HTTP already decoded the body, and the server of the
    # proxy sets the length and the framing.
    DROPPED_RESPONSE_HEADERS = %w[connection content-encoding content-length keep-alive transfer-encoding].freeze
    # The payload limit of a Function URL.
    MAX_BODY_BYTES = 6 * 1024 * 1024
    private_constant :METHODS, :REQUEST_HEADERS, :DROPPED_RESPONSE_HEADERS, :MAX_BODY_BYTES

    def initialize(upstream:, signer:, transport: Transport.new)
      @upstream = upstream
      @signer = signer
      @transport = transport
    end

    def call(env)
      request = Rack::Request.new(env)
      return text(405, "Method Not Allowed") unless METHODS.include?(request.request_method)

      url = upstream_url(request)
      return text(400, "Bad Request") unless url

      body = read_body(request)
      return text(413, "Payload Too Large") unless body

      respond(forward(request.request_method, url, forwarded_headers(env), body))
    rescue Transport::Error, Credentials::Error => e
      text(502, "Bad Gateway: #{e.message}")
    end

    private def forward(method, url, headers, body)
      signature = @signer.sign_request(http_method: method, url: url.to_s, headers:, body:)
      @transport.call(method:, url:, headers: headers.merge(signature.headers), body:)
    end

    private def forwarded_headers(env)
      REQUEST_HEADERS.each_with_object({}) {|(key, name), headers| headers[name] = env[key] if env[key] }
    end

    # The host is the one of the Function URL whatever the path says: a path starting with two
    # slashes is still only a path.
    private def upstream_url(request)
      path = request.path_info
      query = request.query_string
      return nil unless path.start_with?("/") && [path, query].all? {|part| part.match?(/\A[!-~]*\z/) }

      URI::HTTPS.build(host: @upstream.host, path:, query: query.empty? ? nil : query)
    rescue URI::InvalidComponentError
      nil
    end

    # @return [String, nil] nil when the body is over the limit
    private def read_body(request)
      return "" unless request.body

      declared = Integer(request.content_length, 10, exception: false)
      return nil if declared && declared > MAX_BODY_BYTES

      body = request.body.read(MAX_BODY_BYTES + 1) || ""
      body.bytesize > MAX_BODY_BYTES ? nil : body
    end

    private def respond(response)
      headers = response.headers.except(*DROPPED_RESPONSE_HEADERS).transform_values {|values| values.join("\n") }
      headers["location"] = relative(headers["location"]) if headers.key?("location")
      [response.status, headers, [response.body]]
    end

    # The browser talks to the proxy, so a redirect to the Function URL must stay on the proxy.
    private def relative(location)
      uri = URI.parse(location)
      return location unless uri.host == @upstream.host

      "#{uri.path.empty? ? "/" : uri.path}#{"?#{uri.query}" if uri.query}"
    rescue URI::InvalidURIError
      location
    end

    private def text(status, message) = [status, {"content-type" => "text/plain", "cache-control" => "no-store"}, ["#{message}\n"]]
  end
end
