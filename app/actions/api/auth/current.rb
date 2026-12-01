# frozen_string_literal: true

require "rack/protection"

module PastaAtlas
  module Actions
    module API
      module Auth
        class Current < PastaAtlas::Action
          include Deps[
            find_user: "operations.user.find_by_id",
            load_preferences: "operations.user.preferences.load",
            load_profile: "operations.user.profile.load"
          ]

          def handle(request, response)
            actor = current_actor(request)
            return answer_signed_out(request, response) unless actor.signed_in?

            user_id = actor.user_id
            user = find_user.call(user_id:).value_or { return answer_signed_out(request, response) }
            profile_data = load_profile.call(user_id:).value!
            preference = load_preferences.call(user_id:).value!
            json_response(response, {
              user: {
                name: user.name,
                display_name: profile_data[:display_name] || user.name,
                avatar_url: profile_data[:avatar_url]
              },
              preferences: {
                locale: preference.locale,
                timezone: preference.timezone,
                relative_timestamps: preference.relative_timestamps
              },
              omniauth_token: omniauth_token(request)
            })
          rescue ROM::TupleCountMismatchError
            answer_signed_out(request, response)
          end

          # A session can outlive its user, for example when the account is deleted from another
          # device. Drop the stale id so that signing in starts from a clean session.
          private def answer_signed_out(request, response)
            # Session#delete passes the key on as it is, unlike Session#[], and the session is keyed by strings.
            request.session.delete("user_id") if request.session[:user_id]
            json_response(response, {
              user: nil,
              preferences: {locale: nil, timezone: nil, relative_timestamps: false},
              omniauth_token: omniauth_token(request)
            })
          end

          # The sign-in and linking forms post this token to OmniAuth. A page keeps the token it was
          # rendered with, which no longer matches once the session changes, so the forms take a fresh
          # one from here right before they are sent.
          private def omniauth_token(request) = ::Rack::Protection::AuthenticityToken.token(request.session)
        end
      end
    end
  end
end
