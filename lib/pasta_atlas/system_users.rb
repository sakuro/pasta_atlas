# frozen_string_literal: true

module PastaAtlas
  # Accounts the application owns. The seeds create SEEDED; the avatar objects are created by
  # Terraform (terraform/*/s3.tf) under the same keys.
  module SystemUsers
    Definition = Data.define(:name, :display_name, :avatar_s3_key)

    SEEDED = [
      Definition[name: "compilatron", display_name: "Compilatron", avatar_s3_key: "compilatron/avatar/compilatron.png"]
    ].freeze
    public_constant :SEEDED

    # `api`, `admin` and `guest` have no account; nobody can register under these names.
    RESERVED_NAMES = [*SEEDED.map(&:name), "api", "admin", "guest"].freeze
    public_constant :RESERVED_NAMES
  end
end
