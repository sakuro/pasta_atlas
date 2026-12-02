# frozen_string_literal: true

module Admin
  class Slice < Hanami::Slice
    # Hanami skips an action setting that equals the app's, assuming the action inherits the
    # app's base action. The admin actions do not (they have no session or public actor), so the
    # app's headers would never reach them: the values here must differ from the app's.
    #
    # The pages carry the operator's identity, so no cache may store them. They load nothing but
    # their own stylesheet and run no script.
    config.actions.default_headers = {
      "Cache-Control" => "no-store, private",
      "Content-Security-Policy" => "default-src 'none'; base-uri 'none'; form-action 'self'; " \
                                   "frame-ancestors 'none'; style-src 'self'",
      "X-Content-Type-Options" => "nosniff",
      "X-Frame-Options" => "DENY"
    }
  end
end
