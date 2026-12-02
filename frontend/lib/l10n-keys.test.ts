import { describe, expect, it } from "vitest";
import { Junk, Message, parse } from "@fluent/syntax";

// A message id that is not in the messages renders as an empty string, which no type check notices.

const read = (files: Record<string, unknown>): Record<string, string> => files as Record<string, string>;

const frontendSources = Object.values(
  read(
    import.meta.glob(["../**/*.{ts,tsx}", "!../lib/api/gen/**", "!../**/*.test.{ts,tsx}"], {
      query: "?raw",
      import: "default",
      eager: true,
    })
  )
);
// The server answers some errors with the message id the client shows ({ "error": "<id>" }).
// The admin proxy runs on the machine of an administrator and answers with no message id; its HTTP
// header names (user-agent) look like ones.
const serverSources = Object.values(
  read(
    import.meta.glob(["../../app/**/*.rb", "../../lib/**/*.rb", "!../../lib/admin_proxy/**"], {
      query: "?raw",
      import: "default",
      eager: true,
    })
  )
);
const messageFiles = read(
  import.meta.glob("../../app/assets/translations/messages.*.ftl", { query: "?raw", import: "default", eager: true })
);

const englishFile = Object.keys(messageFiles).find((path) => path.endsWith("/messages.en.ftl"));
if (!englishFile) throw new Error("messages.en.ftl is missing");

const englishIds = new Set(
  parse(messageFiles[englishFile], { withSpans: false })
    .body.filter((entry): entry is Message => entry instanceof Message)
    .map((message) => message.id.name)
);
const idPrefixes = new Set(Array.from(englishIds, (id) => id.split("-")[0]));

// These attributes hold CSS classes, element ids and Fluent element names, which look like message ids.
const NOT_MESSAGE_IDS = /\b(?:class|id|data-l10n-name)="[^"]*"/g;

// Every string literal shaped like the message ids (a known first segment and at least one more).
const messageIdsIn = (sources: string[]): string[] =>
  sources
    .flatMap((source) =>
      Array.from(
        source.replace(NOT_MESSAGE_IDS, "").matchAll(/"([a-z][a-z0-9]*(?:-[a-z0-9]+)+)"/g),
        (match) => match[1]
      )
    )
    .filter((id) => idPrefixes.has(id.split("-")[0]));

describe("messages", () => {
  it.each(Object.keys(messageFiles))("%s has no syntax error", (path) => {
    const junk = parse(messageFiles[path], { withSpans: false }).body.filter((entry) => entry instanceof Junk);

    expect(junk.map((entry) => (entry as Junk).content)).toEqual([]);
  });
});

describe("message ids", () => {
  it("are all in the English messages when the frontend uses them", () => {
    const missing = [...new Set(messageIdsIn(frontendSources))].filter((id) => !englishIds.has(id));

    expect(missing).toEqual([]);
  });

  it("are all in the English messages when the server answers with them", () => {
    const missing = [...new Set(messageIdsIn(serverSources))].filter((id) => !englishIds.has(id));

    expect(missing).toEqual([]);
  });

  it("are found in the sources at all", () => {
    expect(messageIdsIn(frontendSources)).toContain("error-unknown");
    expect(messageIdsIn(serverSources)).toContain("error-terms-required");
  });
});
