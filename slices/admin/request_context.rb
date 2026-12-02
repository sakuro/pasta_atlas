# auto_register: false
# frozen_string_literal: true

require "json"

module Admin
  # The Lambda Web Adapter passes the Function URL request context in a header. The Function URL
  # authenticates callers with IAM, so only IAM principals reach the app, and `userArn` says
  # which one.
  module RequestContext
    HEADER = "HTTP_X_AMZN_REQUEST_CONTEXT"
    public_constant :HEADER

    # @return [Operator, nil] nil when the context carries no IAM caller
    def self.operator(header)
      return nil unless header.is_a?(String)

      arn = JSON.parse(header).dig("authorizer", "iam", "userArn")
      arn.is_a?(String) && !arn.empty? ? Operator[arn:] : nil
    rescue JSON::ParserError, TypeError
      nil
    end
  end
end
