# auto_register: false
# frozen_string_literal: true

module Admin
  # The term of the search by name. The longest user name has 15 characters (TextRules::NAME), so
  # a longer term can match nothing and is refused instead.
  module SearchTerm
    MAX_LENGTH = 15
    public_constant :MAX_LENGTH

    # The Unicode White_Space property: String#strip leaves U+3000 (what an IME types) and U+00A0.
    # TextRules has the same pattern as a private constant.
    EDGE_WHITE_SPACE = /\A\p{White_Space}+|\p{White_Space}+\z/
    CONTROL_CHARACTER = /\p{Cc}/
    private_constant :EDGE_WHITE_SPACE, :CONTROL_CHARACTER

    # @param value [String, nil] the `q` parameter
    # @return [String, nil] the term ("" for none), or nil when it is not acceptable: over the
    #   limit, a control character (PostgreSQL cannot store NUL), or not valid UTF-8
    def self.normalize(value)
      return "" if value.nil?
      return nil unless value.valid_encoding?

      term = value.gsub(EDGE_WHITE_SPACE, "")
      term.length > MAX_LENGTH || term.match?(CONTROL_CHARACTER) ? nil : term
    end
  end
end
