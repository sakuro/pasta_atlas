# auto_register: false
# frozen_string_literal: true

module PastaAtlas
  module Policies
    class UserPolicy < PastaAtlas::Policy
      RULES = %i[manage].freeze
      public_constant :RULES

      # System users have no page; they are answered as if they did not exist.
      private def view? = resource.public_profile?

      private def permitted?(rule)
        case rule
        in :manage then resource.id == actor.user.id
        end
      end
    end
  end
end
