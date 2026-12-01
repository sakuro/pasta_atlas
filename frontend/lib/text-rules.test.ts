// @vitest-environment node
import { describe, expect, it } from "vitest";
import casesJson from "../../spec/fixtures/text_rules.json?raw";
import { DISPLAY_NAME_RULE, MAP_NAME_RULE, NAME_RULE, validate } from "./text-rules";

type Case = { rule: string; note: string; input: string; normalized: string; count: number; error: string | null };

const rules = { name: NAME_RULE, display_name: DISPLAY_NAME_RULE, map_name: MAP_NAME_RULE };

// Shared with spec/text_rules_spec.rb, so both sides agree on every case.
const cases = JSON.parse(casesJson) as Case[];

describe("validate", () => {
  it.each(cases)("$rule: $note", ({ rule, input, normalized, count, error }) => {
    expect(validate(rules[rule as keyof typeof rules], input)).toEqual({ normalized, count, error });
  });
});
