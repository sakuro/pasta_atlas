# frozen_string_literal: true

module PastaAtlas
  module Operations
    module User
      # Finds the user named in a /users/:user_name path and checks what the actor may do with them.
      class Authorize < PastaAtlas::Operation
        include Deps["repos.user_repo"]

        def call(actor:, user_name:, rule:)
          user = step find(user_name)
          step Policies::UserPolicy.new(actor, user).authorize(rule)
        end

        private def find(user_name)
          user = user_repo.find_by_name(user_name)
          user ? Success(user) : Failure(:not_found)
        end
      end
    end
  end
end
