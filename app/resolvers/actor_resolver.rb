# frozen_string_literal: true

module PastaAtlas
  module Resolvers
    class ActorResolver
      include Deps["repos.user_repo"]

      # A session can outlive its user, for example when the account is deleted from another device.
      def call(user_id) = user_id && user_repo.find_by_id(user_id) ? Actor::SignedIn[user_id:] : Actor::Anonymous[]
    end
  end
end
