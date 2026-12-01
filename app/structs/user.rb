# frozen_string_literal: true

module PastaAtlas
  module Structs
    class User < PastaAtlas::DB::Struct
      # System users have no public profile or map list.
      def public_profile? = SystemUsers::SEEDED.none? {|system_user| system_user.name == name }
    end
  end
end
