# auto_register: false
# frozen_string_literal: true

module Admin
  # The check of the name typed to confirm a deletion.
  module Confirmation
    # The typed value is normalized as a name is before it is saved, then compared exactly.
    def self.matches?(typed, name)
      typed.is_a?(String) && typed.valid_encoding? && PastaAtlas::TextRules::NAME.validate(typed).normalized == name
    end
  end
end
