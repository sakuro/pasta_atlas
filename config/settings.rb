# frozen_string_literal: true

# The settings are loaded before lib/ is autoloaded.
require_relative "../lib/pasta_atlas/types"

module PastaAtlas
  class Settings < Hanami::Settings
    setting :session_secret, constructor: Types::String
    setting :discord_client_id, constructor: Types::String
    setting :discord_client_secret, constructor: Types::String
    setting :github_client_id, constructor: Types::String
    setting :github_client_secret, constructor: Types::String
    setting :steam_web_api_key, constructor: Types::String
    setting :aws_region, constructor: Types::String
    setting :s3_bucket, constructor: Types::String
    # Settings has its own Types constant (Hanami's), so the application's types are qualified.
    cloudfront_base_url_type = Hanami.env?(:development, :test) ? PastaAtlas::Types::LocalCloudFrontBaseURL : PastaAtlas::Types::CloudFrontBaseURL
    setting :cloudfront_base_url, constructor: cloudfront_base_url_type
    setting :presigned_url_expiry, constructor: Types::Params::Integer.constrained(gteq: 1)
    setting :stale_upload_days, constructor: Types::Params::Integer.constrained(gteq: 1)
    setting :max_upload_image_bytes, constructor: Types::Params::Integer.constrained(gteq: 1)
    setting :max_upload_image_count, constructor: Types::Params::Integer.constrained(gteq: 1)
    setting :sqs_s3_cleanup_queue_url, constructor: Types::String
  end
end
