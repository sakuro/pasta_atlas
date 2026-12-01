# frozen_string_literal: true

require "tzinfo"

module PastaAtlas
  module Actions
    module API
      module Users
        module Preferences
          class Show < PastaAtlas::Action
            include Deps[
              authorize_user: "operations.user.authorize",
              load_preferences: "operations.user.preferences.load"
            ]

            def handle(request, response)
              result = authorize_user.call(
                actor: current_actor(request),
                user_name: request.params[:user_name],
                rule: :manage
              )
              case result
              in Failure(Symbol => status)
                halt status
              in Success(user)
                preference = load_preferences.call(user_id: user.id).value!
                json_response(response, {
                  timezone: preference.timezone,
                  timezone_identifiers: TZInfo::Timezone.all_identifiers,
                  locale: preference.locale,
                  relative_timestamps: preference.relative_timestamps
                })
              end
            end
          end
        end
      end
    end
  end
end
