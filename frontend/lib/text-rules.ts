// How the names users type are normalized and validated. lib/pasta_atlas/text_rules.rb implements the
// same rules, and spec/fixtures/text_rules.json holds the cases both are tested against.

export type TextRule = {
  limit: number;
  // Matches one whitespace character to remove from the edges. String.prototype.trim and Ruby's String#strip
  // disagree on characters such as U+3000 and U+FEFF, so both sides spell out the same set.
  whitespace: RegExp;
  // Must match the whole normalized value.
  requiredPattern: RegExp | null;
  // Must match no part of the normalized value.
  disallowedPattern: RegExp | null;
  // Message ids; a null blankError allows an empty value.
  blankError: string | null;
  tooLongError: string;
  invalidCharsError: string;
};

export type TextValidation = { normalized: string; count: number; error: string | null };

const segmenter = new Intl.Segmenter();

export const countGraphemes = (s: string): number => [...segmenter.segment(s)].length;

// A pattern such as /^\s+|\s+$/ backtracks quadratically in V8 when the whitespace is not at the end, and this
// runs on every keystroke. Every whitespace character is in the BMP, so testing UTF-16 code units is enough.
const stripEdges = (value: string, whitespace: RegExp): string => {
  let start = 0;
  let end = value.length;
  while (start < end && whitespace.test(value[start])) start++;
  while (end > start && whitespace.test(value[end - 1])) end--;
  return value.slice(start, end);
};

const allowedCharacters = (rule: TextRule, value: string): boolean =>
  (rule.requiredPattern === null || rule.requiredPattern.test(value)) &&
  (rule.disallowedPattern === null || !rule.disallowedPattern.test(value));

export const validate = (rule: TextRule, value: string): TextValidation => {
  const stripped = stripEdges(value, rule.whitespace);
  const normalized = VISIBLE_CHAR.test(stripped) ? stripped : "";
  const count = countGraphemes(normalized);
  const codePoints = [...normalized].length;
  const error =
    normalized === ""
      ? rule.blankError
      : !allowedCharacters(rule, normalized)
        ? rule.invalidCharsError
        : count > rule.limit || codePoints > rule.limit * CODE_POINTS_PER_GRAPHEME
          ? rule.tooLongError
          : null;
  return { normalized, count, error };
};

const ASCII_WHITESPACE = /[\t\n\v\f\r ]/;
const UNICODE_WHITESPACE = /\p{White_Space}/u;
// A value with only whitespace, default ignorable characters (such as ZWNJ, variation selectors or Hangul
// fillers) and combining marks looks empty, so it is treated as empty.
const VISIBLE_CHAR = /[^\p{White_Space}\p{Default_Ignorable_Code_Point}\p{M}]/u;
// The grapheme limit alone lets one cluster carry any number of combining marks. Common clusters, such as
// family emoji or subdivision flags, take up to 7 code points.
const CODE_POINTS_PER_GRAPHEME = 10;
// Control characters, line and paragraph separators, and format characters except ZWNJ, ZWJ and the
// variation selectors. The v flag's -- is the set difference that Ruby writes as &&[^...].
const DISALLOWED_CHARS = /[\p{Cc}\p{Zl}\p{Zp}]|[\p{Cf}--[\u{200C}\u{200D}\u{FE00}-\u{FE0F}\u{E0100}-\u{E01EF}]]/v;
const NAME_PATTERN = /^[a-zA-Z0-9](?:[a-zA-Z0-9_-]*[a-zA-Z0-9])?$/;

export const NAME_RULE: TextRule = {
  limit: 15,
  whitespace: ASCII_WHITESPACE,
  requiredPattern: NAME_PATTERN,
  disallowedPattern: null,
  blankError: "error-username-blank",
  tooLongError: "error-username-too-long",
  invalidCharsError: "error-username-invalid-chars",
};

// An empty display_name is stored as nil, and the name is shown in its place.
export const DISPLAY_NAME_RULE: TextRule = {
  limit: 30,
  whitespace: UNICODE_WHITESPACE,
  requiredPattern: null,
  disallowedPattern: DISALLOWED_CHARS,
  blankError: null,
  tooLongError: "error-profile-display-name-too-long",
  invalidCharsError: "error-profile-display-name-invalid-chars",
};

export const MAP_NAME_RULE: TextRule = {
  limit: 30,
  whitespace: UNICODE_WHITESPACE,
  requiredPattern: null,
  disallowedPattern: DISALLOWED_CHARS,
  blankError: "error-map-name-blank",
  tooLongError: "error-map-name-too-long",
  invalidCharsError: "error-map-name-invalid-chars",
};
