# auto_register: false
# frozen_string_literal: true

require "hanami/action"

module Admin
  class Action < Hanami::Action
    REQUEST_CONTEXT_HEADER = "HTTP_X_AMZN_REQUEST_CONTEXT"
    OPERATOR_KEY = "admin.operator"
    private_constant :REQUEST_CONTEXT_HEADER, :OPERATOR_KEY

    before :authenticate

    # Without an operator the request did not come through the IAM-authenticated Function URL
    # (for example, a test client or a misconfigured URL), so nothing is served.
    private def authenticate(request, _response)
      operator = RequestContext.operator(request.env[REQUEST_CONTEXT_HEADER])
      halt :forbidden unless operator

      request.env[OPERATOR_KEY] = operator
    end

    private def operator(request) = request.env[OPERATOR_KEY]
  end
end
