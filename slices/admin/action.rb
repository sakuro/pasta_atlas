# auto_register: false
# frozen_string_literal: true

require "hanami/action"

module Admin
  class Action < Hanami::Action
    FETCH_SITE_HEADER = "HTTP_SEC_FETCH_SITE"
    SAFE_METHODS = %w[GET HEAD].freeze
    OPERATOR_KEY = "admin.operator"
    private_constant :FETCH_SITE_HEADER, :SAFE_METHODS
    public_constant :OPERATOR_KEY

    before :authenticate
    before :verify_fetch_site

    # Without an operator the request did not come through the IAM-authenticated Function URL
    # (for example, a test client or a misconfigured URL), so nothing is served.
    private def authenticate(request, _response)
      operator = RequestContext.operator(request.env[RequestContext::HEADER])
      halt :forbidden unless operator

      request.env[OPERATOR_KEY] = operator
    end

    # The signing proxy checks the origin of a request that changes something; this is the second
    # check. A browser tells where a request comes from in Sec-Fetch-Site; a page of another site,
    # or of another port of the same host, is not "same-origin".
    private def verify_fetch_site(request, _response)
      return if SAFE_METHODS.include?(request.request_method)

      halt :forbidden unless request.get_header(FETCH_SITE_HEADER) == "same-origin"
    end

    private def operator(request) = request.env[OPERATOR_KEY]
  end
end
