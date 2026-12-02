# frozen_string_literal: true

module Admin
  module Queries
    # The users of the list page, with what the table shows, in one query.
    class UserList
      include Deps["db.gateway"]

      PER_PAGE = 20
      public_constant :PER_PAGE

      Row = Data.define(:name, :display_name, :providers, :map_count, :joined_at)
      public_constant :Row

      Page = Data.define(:rows, :total, :number, :per_page)
      public_constant :Page

      class Page
        def total_pages = [(total + per_page - 1) / per_page, 1].max
      end

      PROVIDERS = Sequel.lit("(SELECT string_agg(provider, ',' ORDER BY created_at, id) FROM credentials WHERE credentials.user_id = users.id)")
      MAP_COUNT = Sequel.lit("(SELECT count(*) FROM maps WHERE maps.user_id = users.id)")
      private_constant :PROVIDERS, :MAP_COUNT

      # @param term [String] a part of the user name, as Admin::SearchTerm returns it; "" for all
      # @param page [Integer] from 1
      # @return [Page]
      def call(term:, page:)
        matching = matching(term)
        rows = matching
          .left_join(:user_profiles, user_id: :id)
          .select(
            Sequel[:users][:name],
            Sequel[:user_profiles][:display_name],
            Sequel[:user_profiles][:created_at].as(:joined_at),
            PROVIDERS.as(:providers),
            MAP_COUNT.as(:map_count)
          )
          .order(Sequel.desc(Sequel[:user_profiles][:created_at], nulls: :last), Sequel.desc(Sequel[:users][:id]))
          .limit(PER_PAGE)
          .offset((page - 1) * PER_PAGE)
          .map {|row| build(row) }

        Page[rows:, total: matching.count, number: page, per_page: PER_PAGE]
      end

      private def matching(term)
        users = ManagedUsers.scope(gateway.connection[:users])
        return users if term.empty?

        # %term% cannot use a btree index, so this scans `users` sequentially; that is fine for the
        # expected number of users (pg_trgm with a GIN index if it grows).
        # escape_like puts a backslash before \, % and _, which is the escape character of
        # PostgreSQL's LIKE; the value is quoted as a string literal.
        users.where(Sequel.ilike(Sequel[:users][:name], "%#{users.escape_like(term)}%"))
      end

      private def build(row)
        Row[
          name: row[:name],
          display_name: row[:display_name],
          providers: row[:providers].to_s.split(","),
          map_count: row[:map_count],
          joined_at: row[:joined_at]
        ]
      end
    end
  end
end
