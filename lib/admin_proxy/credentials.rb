# frozen_string_literal: true

require "English"
require "aws-sigv4"
require "json"
require "time"

module AdminProxy
  # Credentials of an AWS CLI profile, read through `aws configure export-credentials`.
  #
  # The CLI resolves whatever the profile uses (an assumed role with MFA, IAM Identity Center, a
  # credential process), so moving the administrators to another sign-in method changes the
  # profile and nothing here.
  class Credentials
    class Error < StandardError
    end

    # Credentials are renewed this long before they expire, so that a request signed just before
    # the end is not rejected on arrival.
    RENEW_BEFORE_EXPIRY = 300

    # The environment of a development shell points the AWS CLI at the local emulator, and the
    # profile of the shell would override the one asked for.
    CLEARED_ENVIRONMENT = {
      "AWS_ENDPOINT_URL" => nil,
      "AWS_ENDPOINT_URL_STS" => nil,
      "AWS_PROFILE" => nil
    }.freeze
    private_constant :RENEW_BEFORE_EXPIRY, :CLEARED_ENVIRONMENT

    # The child keeps the terminal of the proxy: a profile that asks for an MFA code prompts there.
    DEFAULT_EXPORTER = ->(profile) {
      command = ["aws", "configure", "export-credentials", "--profile", profile, "--format", "process"]
      output = IO.popen(CLEARED_ENVIRONMENT, command, in: :in, &:read)
      raise Error, "aws configure export-credentials failed for the profile #{profile}" unless $CHILD_STATUS.success?

      output
    }
    private_constant :DEFAULT_EXPORTER

    def initialize(profile:, exporter: DEFAULT_EXPORTER, clock: Time)
      @profile = profile
      @exporter = exporter
      @clock = clock
      @mutex = Mutex.new
      @credentials = nil
      @expires_at = nil
    end

    # The method name is what Aws::Sigv4::Signer expects of a credentials provider.
    def credentials
      @mutex.synchronize do
        renew if stale?
        @credentials
      end
    end

    private def stale?
      @credentials.nil? || (!@expires_at.nil? && @expires_at - @clock.now <= RENEW_BEFORE_EXPIRY)
    end

    private def renew
      document = JSON.parse(@exporter.call(@profile))
      access_key_id, secret_access_key = document.values_at("AccessKeyId", "SecretAccessKey")
      raise Error, "unexpected output of aws configure export-credentials: no access key" unless access_key_id && secret_access_key

      @credentials = Aws::Sigv4::Credentials.new(access_key_id:, secret_access_key:, session_token: document["SessionToken"])
      @expires_at = document["Expiration"] && Time.iso8601(document["Expiration"])
    rescue JSON::ParserError, TypeError, ArgumentError => e
      raise Error, "unexpected output of aws configure export-credentials: #{e.message}"
    end
  end
end
