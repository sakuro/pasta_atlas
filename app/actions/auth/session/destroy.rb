# frozen_string_literal: true

module PastaAtlas
  module Actions
    module Auth
      module Session
        class Destroy < PastaAtlas::Action
          def handle(request, response)
            request.session.clear
            response.redirect_to routes.path(:root)
          end

          # A token of a session that has already ended changes nothing: signing out clears the session
          # either way, so the request goes on to the same redirect.
          private def handle_invalid_csrf_token(_request, response) = response.session.clear
        end
      end
    end
  end
end
