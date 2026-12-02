# frozen_string_literal: true

require_relative "../middleware/dev_operator"
require_relative "../origin"

module Admin
  class Slice < Hanami::Slice
    # Where config/routes.rb of the app mounts the slice.
    MOUNT_PATH = "/admin"
    public_constant :MOUNT_PATH

    # The components of the app the slice uses: the database (read queries) and the deletion of a
    # user. `logger` and `settings` are shared by default.
    config.shared_app_component_keys += %w[db.gateway operations.user.destroy]

    # Hanami skips an action setting that equals the app's, assuming the action inherits the
    # app's base action. The admin actions do not (they have no session or public actor), so the
    # app's headers would never reach them: the values here must differ from the app's.
    #
    # The pages carry the operator's identity, so no cache may store them.
    config.actions.default_headers = {
      "Cache-Control" => "no-store, private",
      "X-Content-Type-Options" => "nosniff",
      "X-Frame-Options" => "DENY",
      # The page loads a stylesheet from the public site; without this the Referer would tell that
      # site the address of the local proxy and of the page.
      "Referrer-Policy" => "no-referrer"
    }

    # Hanami builds the Content-Security-Policy header from this setting and applies it over
    # default_headers, so a policy given there would be dropped. The slice starts with the policy
    # of the app, which allows what the public pages need. The admin pages run no script and load
    # nothing but the stylesheet of the public site, whose origin is the one of APP_BASE_URL.
    app_origin = Origin.of(ENV.fetch("APP_BASE_URL", nil))

    policy = config.actions.content_security_policy
    policy.to_s.split(";").each {|directive| policy.delete(directive.split.first.tr("-", "_").to_sym) }
    policy[:base_uri] = "'none'"
    policy[:default_src] = "'none'"
    policy[:form_action] = "'self'"
    policy[:frame_ancestors] = "'none'"
    policy[:style_src] = ["'self'", app_origin].compact.join(" ")

    config.middleware.use Admin::Middleware::DevOperator, ENV.fetch("ADMIN_DEV_OPERATOR", nil)
  end
end
