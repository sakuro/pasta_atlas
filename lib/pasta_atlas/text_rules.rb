# frozen_string_literal: true

require "dry/monads"

module PastaAtlas
  # How the names users type are normalized and validated. frontend/lib/text-rules.ts implements the
  # same rules, and spec/fixtures/text_rules.json holds the cases both are tested against.
  module TextRules
    # A required_pattern must match the whole normalized value; a disallowed_pattern must match no part
    # of it. A nil blank_error allows an empty value.
    Rule = Data.define(
      :limit,
      :strip_pattern,
      :required_pattern,
      :disallowed_pattern,
      :blank_error,
      :too_long_error,
      :invalid_chars_error
    )
    public_constant :Rule

    # The error is a message id of the translations, or nil.
    Validation = Data.define(:normalized, :count, :error)
    public_constant :Validation

    class Validation
      include Dry::Monads[:result]

      # Lets an operation pass the validation to Dry::Operation#step, which calls to_result.
      def to_result = error ? Failure([:invalid, error]) : Success(normalized)
    end

    class Rule
      def validate(value)
        stripped = value.gsub(strip_pattern, "")
        normalized = stripped.match?(VISIBLE_CHAR) ? stripped : ""
        count = normalized.scan(/\X/).size
        Validation[normalized:, count:, error: error_for(normalized, count)]
      end

      private def error_for(normalized, count)
        return blank_error if normalized.empty?
        return invalid_chars_error unless allowed_characters?(normalized)
        return too_long_error if count > limit || normalized.length > limit * CODE_POINTS_PER_GRAPHEME

        nil
      end

      private def allowed_characters?(value)
        return false if required_pattern && !value.match?(required_pattern)
        return false if disallowed_pattern&.match?(value)

        true
      end
    end

    # String#strip and JavaScript's String.prototype.trim disagree on characters such as U+3000 and
    # U+FEFF, so both sides spell out the same patterns.
    ASCII_WHITESPACE_AT_EDGES = /\A[\t\n\v\f\r ]+|[\t\n\v\f\r ]+\z/
    private_constant :ASCII_WHITESPACE_AT_EDGES

    UNICODE_WHITESPACE_AT_EDGES = /\A\p{White_Space}+|\p{White_Space}+\z/
    private_constant :UNICODE_WHITESPACE_AT_EDGES

    # A value with only whitespace, default ignorable characters (such as ZWNJ, variation selectors or
    # Hangul fillers) and combining marks looks empty, so it is treated as empty.
    VISIBLE_CHAR = /[^\p{White_Space}\p{Default_Ignorable_Code_Point}\p{M}]/
    private_constant :VISIBLE_CHAR

    # The grapheme limit alone lets one cluster carry any number of combining marks. Common clusters,
    # such as family emoji or subdivision flags, take up to 7 code points.
    CODE_POINTS_PER_GRAPHEME = 10
    private_constant :CODE_POINTS_PER_GRAPHEME

    # Rejected anywhere: control characters, line and paragraph separators, and format characters
    # (bidirectional controls, invisible characters) except those text needs:
    #   U+200C ZWNJ: Persian and Urdu spelling
    #   U+200D ZWJ: emoji sequences (e.g. 👨‍💻)
    #   U+FE00–U+FE0F, U+E0100–U+E01EF: variation selectors (e.g. ❤️, CJK ideograph variants)
    DISALLOWED_CHARS = /[\p{Cc}\p{Zl}\p{Zp}]|[\p{Cf}&&[^\u{200C}\u{200D}\u{FE00}-\u{FE0F}\u{E0100}-\u{E01EF}]]/
    private_constant :DISALLOWED_CHARS

    # A name appears in URLs (/@name), so it keeps to ASCII letters, digits, hyphens and underscores.
    NAME_PATTERN = /\A[a-zA-Z0-9](?:[a-zA-Z0-9_-]*[a-zA-Z0-9])?\z/
    private_constant :NAME_PATTERN

    NAME = Rule[
      limit: 15,
      strip_pattern: ASCII_WHITESPACE_AT_EDGES,
      required_pattern: NAME_PATTERN,
      disallowed_pattern: nil,
      blank_error: "error-username-blank",
      too_long_error: "error-username-too-long",
      invalid_chars_error: "error-username-invalid-chars"
    ]
    public_constant :NAME

    # An empty display_name is stored as nil, and the name is shown in its place.
    DISPLAY_NAME = Rule[
      limit: 30,
      strip_pattern: UNICODE_WHITESPACE_AT_EDGES,
      required_pattern: nil,
      disallowed_pattern: DISALLOWED_CHARS,
      blank_error: nil,
      too_long_error: "error-profile-display-name-too-long",
      invalid_chars_error: "error-profile-display-name-invalid-chars"
    ]
    public_constant :DISPLAY_NAME

    MAP_NAME = Rule[
      limit: 30,
      strip_pattern: UNICODE_WHITESPACE_AT_EDGES,
      required_pattern: nil,
      disallowed_pattern: DISALLOWED_CHARS,
      blank_error: "error-map-name-blank",
      too_long_error: "error-map-name-too-long",
      invalid_chars_error: "error-map-name-invalid-chars"
    ]
    public_constant :MAP_NAME
  end
end
