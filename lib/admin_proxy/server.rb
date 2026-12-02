# frozen_string_literal: true

require "aws-sigv4"
require "ipaddr"
require "puma"
require "puma/configuration"
require "puma/launcher"
require "securerandom"
require "socket"
require "uri"

require_relative "credentials"
require_relative "forwarder"
require_relative "gate"

module AdminProxy
  # Runs the proxy on the loopback interface, and only there: it signs for whoever reaches it.
  class Server
    LOOPBACK = IPAddr.new(Socket::INADDR_LOOPBACK, Socket::AF_INET).to_s.freeze
    FUNCTION_URL_HOST = /\A[a-z0-9]+\.lambda-url\.(?<region>[a-z0-9-]+)\.on\.aws\z/
    private_constant :LOOPBACK, :FUNCTION_URL_HOST

    # @param url [String] the Function URL of the admin function
    # @param profile [String] the AWS CLI profile of the administrator
    # @param port [Integer]
    # @raise [ArgumentError] when the URL is not a Function URL
    def initialize(url:, profile:, port:)
      upstream = URI.parse(url)
      region = upstream.host&.match(FUNCTION_URL_HOST)&.[](:region)
      raise ArgumentError, "not a Lambda Function URL: #{url}" unless upstream.scheme == "https" && region

      @credentials = Credentials.new(profile:)
      @port = port
      @token = SecureRandom.urlsafe_base64(32)
      signer = Aws::Sigv4::Signer.new(service: "lambda", region:, credentials_provider: @credentials)
      @app = Gate.new(Forwarder.new(upstream:, signer:), token: @token, port:)
    end

    # Blocks until the server is stopped.
    def start
      # Read now so that an MFA prompt comes before the server starts, not with the first page.
      @credentials.credentials

      puts "Open http://#{LOOPBACK}:#{@port}/admin?token=#{@token}"
      Puma::Launcher.new(configuration).run
    end

    private def configuration
      app = @app
      port = @port
      Puma::Configuration.new do |config|
        config.bind "tcp://#{LOOPBACK}:#{port}"
        config.app app
        config.environment "production"
        config.threads 1, 4
      end
    end
  end
end
