import { adjectives, animals, colors, uniqueNamesGenerator } from "unique-names-generator";
import { MAP_NAME_RULE, validate } from "./text-rules";

const generateCandidate = (): string => {
  const raw = uniqueNamesGenerator({ dictionaries: [adjectives, colors, animals], separator: " ", style: "lowerCase" });
  return raw.charAt(0).toUpperCase() + raw.slice(1);
};

// About 0.7% of the combinations exceed the limit, so a retry is rarely needed.
export const generateMapName = (): string => {
  for (;;) {
    const name = generateCandidate();
    if (validate(MAP_NAME_RULE, name).error === null) return name;
  }
};
