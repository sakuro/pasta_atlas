# auto_register: false
# frozen_string_literal: true

require "json"

module Admin
  module Middleware
    # A browser cannot send the request context the Function URL adds, so on the development
    # server this sets a fixed operator (ADMIN_DEV_OPERATOR) when the request has none.
    #
    # It is registered in every environment and acts only in development: `mise.toml` loads
    # `.env.development` into every mise task, so the variable is also set while the tests run.
    class DevOperator
      def initialize(app, operator_arn, development: Hanami.env?(:development))
        @app = app
        @context = JSON.generate({authorizer: {iam: {userArn: operator_arn}}}) if development && operator_arn
      end

      def call(env)
        env[RequestContext::HEADER] ||= @context if @context
        @app.call(env)
      end
    end
  end
end
