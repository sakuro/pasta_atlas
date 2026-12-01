# frozen_string_literal: true

module PastaAtlas
  module Actions
    module Spa
      class User < PastaAtlas::Action
        include Deps[authorize_user: "operations.user.authorize"]

        def handle(request, response)
          result = authorize_user.call(actor: current_actor(request), user_name: request.params[:user_name], rule: :view)
          response.status = 404 if result.failure?
        end
      end
    end
  end
end
