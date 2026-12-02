# frozen_string_literal: true

module Admin
  module Queries
    # A user, with the profile, the sign-in methods and the maps, for the page of the user and for
    # the deletion (which needs `id` and `name`).
    class UserDetail
      include Deps["db.gateway"]

      Detail = Data.define(:id, :name, :display_name, :joined_at, :credentials, :maps)
      public_constant :Detail

      class Detail
        def generation_total = maps.sum(&:generation_count)
      end

      Credential = Data.define(:provider, :linked_at)
      MapSummary = Data.define(:name, :mapshot_map_id, :generation_count, :last_generation_at)
      public_constant :Credential, :MapSummary

      # @param name [String] compared exactly, case included
      # @return [Detail, nil] nil for an unknown user and for a system user
      def call(name:)
        # PostgreSQL raises on invalid UTF-8 and on NUL, and the name comes from a path.
        return nil unless name.valid_encoding? && !name.include?("\0")

        user = ManagedUsers.scope(db[:users]).where(name:).first
        return nil unless user

        profile = db[:user_profiles].where(user_id: user[:id]).first || {}
        Detail[
          id: user[:id],
          name: user[:name],
          display_name: profile[:display_name],
          # The users table has no timestamp: the creation of the profile row stands for the sign-up.
          joined_at: profile[:created_at],
          credentials: credentials_of(user[:id]),
          maps: maps_of(user[:id])
        ]
      end

      private def db = gateway.connection

      private def credentials_of(user_id)
        db[:credentials]
          .where(user_id:)
          .order(:created_at, :id)
          .select_map(%i[provider created_at])
          .map {|provider, linked_at| Credential[provider:, linked_at:] }
      end

      private def maps_of(user_id)
        db[:maps]
          .left_join(:generations, map_id: :id)
          .where(Sequel[:maps][:user_id] => user_id)
          .group(Sequel[:maps][:id])
          .select(
            Sequel[:maps][:display_name],
            Sequel[:maps][:mapshot_map_id],
            Sequel.function(:count, Sequel[:generations][:id]).as(:generation_count),
            Sequel.function(:max, Sequel[:generations][:created_at]).as(:last_generation_at)
          )
          .order(Sequel.desc(Sequel[:maps][:created_at]), Sequel.desc(Sequel[:maps][:id]))
          .map {|row|
            MapSummary[
              name: row[:display_name],
              mapshot_map_id: row[:mapshot_map_id],
              generation_count: row[:generation_count],
              last_generation_at: row[:last_generation_at]
            ]
          }
      end
    end
  end
end
