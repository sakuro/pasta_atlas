# frozen_string_literal: true

module PastaAtlas
  module Actions
    module API
      module Users
        module Preferences
          class Update < PastaAtlas::Action
            include Deps[
              authorize_user: "operations.user.authorize",
              update_preferences: "operations.user.preferences.update"
            ]

            params do
              required(:user_name).filled(:string)
              optional(:timezone).maybe(:string)
              optional(:locale).maybe(:string)
              required(:relative_timestamps).value(PastaAtlas::Types::Strict::Bool)
            end

            def handle(request, response)
              halt :bad_request unless request.params.valid?

              result = authorize_user.call(
                actor: current_actor(request),
                user_name: request.params[:user_name],
                rule: :manage
              )
              case result
              in Failure(Symbol => status)
                halt status
              in Success(user)
                case update_preferences.call(
                  user:,
                  timezone: request.params[:timezone],
                  locale: request.params[:locale],
                  relative_timestamps: request.params[:relative_timestamps]
                )
                in Failure(Symbol => status)
                  halt status
                in Success({locale:, **})
                  json_response(response, {locale:})
                end
              end
            end
          end
        end
      end
    end
  end
end
