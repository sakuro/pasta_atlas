# auto_register: false
# frozen_string_literal: true

module Admin
  # The admin interface manages every user but the system users, which have no page and no owner.
  module ManagedUsers
    # @param dataset [Sequel::Dataset] a dataset of `users`
    def self.scope(dataset) = dataset.exclude(Sequel[:users][:name] => PastaAtlas::SystemUsers::SEEDED.map(&:name))
  end
end
