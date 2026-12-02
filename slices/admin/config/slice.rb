# frozen_string_literal: true

module Admin
  class Slice < Hanami::Slice
    # Hanami skips an action setting that equals the app's, assuming the action inherits the
    # app's base action. The admin actions do not (they have no session or public actor), so the
    # app's headers would never reach them: the values here must differ from the app's.
    #
    # The pages carry the operator's identity, so no cache may store them.
    config.actions.default_headers = {
      "Cache-Control" => "no-store, private",
      "X-Content-Type-Options" => "nosniff",
      "X-Frame-Options" => "DENY"
    }

    # Hanami builds the Content-Security-Policy header from this setting and applies it over
    # default_headers, so a policy given there would be dropped. The slice starts with the policy
    # of the app, which allows what the public pages need. The admin pages load nothing but a
    # stylesheet of their own origin and run no script.
    policy = config.actions.content_security_policy
    policy.to_s.split(";").each {|directive| policy.delete(directive.split.first.tr("-", "_").to_sym) }
    policy[:base_uri] = "'none'"
    policy[:default_src] = "'none'"
    policy[:form_action] = "'self'"
    policy[:frame_ancestors] = "'none'"
    policy[:style_src] = "'self'"
  end
end
