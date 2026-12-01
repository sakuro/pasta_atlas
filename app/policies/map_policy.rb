# auto_register: false
# frozen_string_literal: true

module PastaAtlas
  module Policies
    class MapPolicy < PastaAtlas::Policy
      RULES = %i[rename delete].freeze
      public_constant :RULES

      # Every map is public.
      private def view? = true

      private def permitted?(rule)
        case rule
        in :rename | :delete then owner?
        end
      end

      private def owner? = actor.signed_in_as?(resource.user_id)
    end
  end
end
