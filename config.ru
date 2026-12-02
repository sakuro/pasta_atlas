# frozen_string_literal: true

require_relative "lib/lambda_support/bootstrap"
LambdaSupport::Bootstrap.load_secrets

require "hanami/boot"

if Hanami.env?(:development)
  # In watch mode, assets (app.css, FTL files, etc.) are served with non-hashed URLs,
  # making them susceptible to browser caching between rebuilds.
  #
  # config.middleware.use cannot solve this: user middlewares are appended after
  # Hanami::Middleware::Assets in the Rack stack (see hanami/slice.rb), so Rack::Static
  # short-circuits asset requests before inner middlewares are ever called.
  #
  # Wrapping Hanami.app here places this middleware outside Hanami::Middleware::Assets,
  # allowing it to add Cache-Control: no-cache to asset responses.
  use(Class.new do
    def initialize(app) = @app = app

    def call(env)
      status, headers, body = @app.call(env)
      headers["cache-control"] = "no-cache" if env["PATH_INFO"].start_with?("/assets/")
      [status, headers, body]
    end
  end)
end

# A Function URL that requires IAM authentication is not reachable through CloudFront, so it has
# no origin secret to check. The admin function shares the SSM prefix, and with it the secret of
# the public one, which would otherwise reject every request.
unless ENV["FUNCTION_URL_AUTH_TYPE"] == "AWS_IAM"
  # Fail closed: where secrets come from SSM (Lambda), a missing secret must stop the boot
  # instead of leaving the public Function URL unprotected.
  origin_verify_secret = ENV.fetch("ORIGIN_VERIFY_SECRET", nil)
  raise KeyError, "ORIGIN_VERIFY_SECRET is not set" if origin_verify_secret.nil? && ENV.key?("SSM_PARAMETER_PREFIX")

  use PastaAtlas::Middleware::OriginVerify, secret: origin_verify_secret if origin_verify_secret
end

run Hanami.app
