# frozen_string_literal: true

module Admin
  module Actions
    module Users
      class Show < Admin::Action
        include Deps["queries.user_detail"]

        def handle(request, response)
          user = user_detail.call(name: request.params[:name])
          halt :not_found unless user

          response.render(view, user:)
        end
      end
    end
  end
end
