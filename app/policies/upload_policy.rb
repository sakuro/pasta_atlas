# auto_register: false
# frozen_string_literal: true

module PastaAtlas
  module Policies
    # The map decides ownership: an upload belongs to whoever owns the map of its generation.
    class UploadPolicy < PastaAtlas::Policy
      RULES = %i[update].freeze
      public_constant :RULES

      def initialize(actor, upload:, map:)
        super(actor, upload)
        @map = map
      end

      private attr_reader :map

      # An upload in progress is private to its uploader; anyone else is told it does not exist.
      private def view? = owner?

      private def permitted?(rule)
        case rule
        in :update then owner?
        end
      end

      private def owner? = actor.signed_in? && map.user_id == actor.user.id
    end
  end
end
