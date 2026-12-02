# frozen_string_literal: true

require "rack"

module AdminProxy
  # The proxy signs every request it forwards, so to a browser it is an ambient credential:
  # without a gate, any page open in the same browser could make the administrator's requests.
  #
  # - The Host header must name the proxy, which keeps a rebinding DNS name from reaching it.
  # - A token that the proxy prints at startup, exchanged once for a SameSite=Strict cookie, must
  #   accompany every request. A page that does not know the token cannot send it.
  # - A request that changes something must come from the proxy's own origin. Cookies are shared
  #   by every port of a host, so another local server is same-site and would pass the cookie.
  class Gate
    COOKIE_NAME = "admin_proxy_token"
    SAFE_METHODS = %w[GET HEAD].freeze
    private_constant :COOKIE_NAME, :SAFE_METHODS

    def initialize(app, token:, port:)
      @app = app
      @token = token
      @origins = ["http://127.0.0.1:#{port}", "http://localhost:#{port}"].freeze
    end

    def call(env)
      request = Rack::Request.new(env)
      return forbidden unless own_host?(request)
      return exchange_token(request) if request.GET.key?("token")
      return forbidden unless token?(request.cookies[COOKIE_NAME])
      return forbidden if changes_from_elsewhere?(request)

      @app.call(env)
    end

    private def own_host?(request) = @origins.include?("http://#{request.get_header("HTTP_HOST")}")

    private def token?(value) = value.is_a?(String) && Rack::Utils.secure_compare(value, @token)

    private def changes_from_elsewhere?(request)
      return false if SAFE_METHODS.include?(request.request_method)

      site = request.get_header("HTTP_SEC_FETCH_SITE")
      return site != "same-origin" if site

      !@origins.include?(request.get_header("HTTP_ORIGIN"))
    end

    # The token comes in the URL the proxy printed. It is taken out of the address at once, so
    # that it stays out of the history and out of the Referer of later requests.
    private def exchange_token(request)
      path = request.path
      return forbidden unless request.get? && token?(request.GET["token"]) && !path.start_with?("//")

      query = Rack::Utils.build_query(request.GET.except("token"))
      location = query.empty? ? path : "#{path}?#{query}"
      cookie = "#{COOKIE_NAME}=#{@token}; Path=/; HttpOnly; SameSite=Strict"
      [302, {"location" => location, "set-cookie" => cookie, "cache-control" => "no-store"}, []]
    end

    private def forbidden = [403, {"content-type" => "text/plain", "cache-control" => "no-store"}, ["Forbidden\n"]]
  end
end
