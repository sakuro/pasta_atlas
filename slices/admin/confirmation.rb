# auto_register: false
# frozen_string_literal: true

module Admin
  # The check of the name typed to confirm a deletion. TextRules is not used: it validates a new
  # name against the current rules, and a name made under an older rule might fail them, which
  # would make that user impossible to delete.
  module Confirmation
    # What the app removes from a name before it saves it (TextRules::NAME).
    ASCII_WHITE_SPACE_AT_EDGES = /\A[\t\n\v\f\r ]+|[\t\n\v\f\r ]+\z/
    private_constant :ASCII_WHITE_SPACE_AT_EDGES

    def self.matches?(typed, name)
      typed.is_a?(String) && typed.valid_encoding? && typed.gsub(ASCII_WHITE_SPACE_AT_EDGES, "") == name
    end
  end
end
