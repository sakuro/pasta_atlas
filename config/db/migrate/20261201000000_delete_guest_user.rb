# frozen_string_literal: true

ROM::SQL.migration do
  up do
    guest_id = from(:users).where(name: "guest").get(:id)

    if guest_id
      # Maps cascade on delete and would take their generations with them while their S3 objects
      # stayed behind, so a map of this user has to be dealt with before the user can go.
      map_count = from(:maps).where(user_id: guest_id).count
      raise RuntimeError, "The guest user owns #{map_count} map(s); delete them first" if map_count.positive?

      from(:users).where(id: guest_id).delete
    end
  end

  down do
    # The user is not recreated: nothing refers to it any more.
  end
end
