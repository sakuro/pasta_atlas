# auto_register: false
# frozen_string_literal: true

module PastaAtlas
  module Policies
    class MapPolicy < PastaAtlas::Policy
      RULES = %i[rename delete].freeze
      public_constant :RULES

      # Uploading creates a map of the actor's own or adds a generation to one.
      def self.authorize_upload(actor) = require_signed_in(actor)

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
