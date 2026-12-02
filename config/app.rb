# frozen_string_literal: true

require "hanami"
require "omniauth"
require_relative "../app/logging/production_formatter"
require_relative "../app/middleware/reverse_proxy_fix"
require "omniauth-discord"
require "omniauth-github"
require "omniauth-steam"

# ruby-openid verifies the server certificate only when a CA file is set; without one it
# silently uses VERIFY_NONE for the requests that confirm a Steam sign-in.
OpenID.fetcher.ca_file = OpenSSL::X509::DEFAULT_CERT_FILE

module PastaAtlas
  class App < Hanami::App
    config.inflections do |i|
      i.acronym "OAuth"
    end

    # Hanami loads every slice when this is nil. The admin slice trusts the request context header,
    # which a viewer can forge on the public Function URL, so a slice must be asked for by name
    # (HANAMI_SLICES=admin) and is otherwise left out.
    config.slices ||= []

    if Hanami.env?(:production)
      Dry::Logger.register_formatter(:production, PastaAtlas::Logging::ProductionFormatter)
      config.logger.formatter = :production
    end

    # Hanami Action parses a request body only for the accepted formats; without this the
    # JSON bodies of the API are ignored.
    config.actions.formats.accept :html, :json

    # Every action response can carry the session cookie, a per-session CSRF token or a login
    # redirect, so none of them may be stored by a shared cache. CloudFront is configured not to
    # cache the app, but that must not be the only protection. Default headers also reach halted
    # and failed responses, which a per-response header would miss. Hanami drops the header from
    # 204 and 304 responses; the 204s here answer PATCH and DELETE, which caches do not store.
    config.actions.default_headers["Cache-Control"] = "no-store, private"

    config.actions.sessions = :cookie, {
      key: "pasta_atlas.session",
      secret: settings.session_secret,
      expire_after: 60 * 60 * 24 * 365,
      secure: Hanami.env?(:production)
    }

    OmniAuth.config.failure_raise_out_environments = []
    OmniAuth.config.before_request_phase = ->(env) {
      env["rack.session"][:steam_pending] = true if env["PATH_INFO"] == "/auth/steam"
    }

    if (base_url = ENV.fetch("APP_BASE_URL", nil))
      OmniAuth.config.full_host = base_url
      config.middleware.use PastaAtlas::Middleware::ReverseProxyFix, base_url:
    end

    config.middleware.use OmniAuth::Builder do
      provider :discord,
        PastaAtlas::App.settings.discord_client_id,
        PastaAtlas::App.settings.discord_client_secret,
        scope: "identify"
      provider :github,
        PastaAtlas::App.settings.github_client_id,
        PastaAtlas::App.settings.github_client_secret,
        scope: "read:user"
      provider :steam,
        PastaAtlas::App.settings.steam_web_api_key
    end

    config.actions.content_security_policy[:form_action] += " https://discord.com https://github.com https://steamcommunity.com"
    config.actions.content_security_policy[:img_src] += " blob: https://avatars.steamstatic.com"
    config.actions.content_security_policy[:font_src] += " https://fonts.gstatic.com"

    if Hanami.env?(:development)
      config.actions.content_security_policy[:connect_src] += " http://localhost:4566"
      config.actions.content_security_policy[:img_src] += " http://localhost:4566"
    else
      s3_origin = "https://#{settings.s3_bucket}.s3.#{settings.aws_region}.amazonaws.com"
      cloudfront_origin = settings.cloudfront_base_url.to_s
      config.actions.content_security_policy[:connect_src] += " #{s3_origin} #{cloudfront_origin}"
      config.actions.content_security_policy[:img_src] += " #{cloudfront_origin}"
    end
  end
end
