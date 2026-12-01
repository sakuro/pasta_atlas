import { afterEach, describe, expect, it } from "vitest";
import { render } from "@solidjs/web";
import { CountedTextField } from "./CountedTextField";
import { DISPLAY_NAME_RULE, MAP_NAME_RULE } from "../lib/text-rules";

describe("CountedTextField", () => {
  let dispose: (() => void) | undefined;

  afterEach(() => {
    dispose?.();
    document.body.innerHTML = "";
  });

  const mount = (value: string, rule = MAP_NAME_RULE, help?: string): HTMLElement => {
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => <CountedTextField rule={rule} value={value} onInput={() => undefined} help={help} />,
      container
    );
    return container;
  };

  const counter = (container: HTMLElement): HTMLElement => container.querySelector<HTMLElement>(".button.is-static")!;

  it("counts the grapheme clusters of the value without the whitespace at its edges", () => {
    const container = mount("　Nauvis　");

    expect(counter(container).textContent).toBe("6 / 30");
    expect(counter(container).classList.contains("has-text-danger")).toBe(false);
  });

  it("highlights the counter and shows the error above the limit", () => {
    const container = mount("あ".repeat(31));

    expect(counter(container).classList.contains("has-text-danger")).toBe(true);
    expect(container.querySelector(".help.is-danger")?.getAttribute("data-l10n-id")).toBe("error-map-name-too-long");
  });

  it("highlights the counter when combining marks make the value too long", () => {
    const container = mount("a" + "́".repeat(300));

    expect(counter(container).textContent).toBe("1 / 30");
    expect(counter(container).classList.contains("has-text-danger")).toBe(true);
  });

  it("shows the error for disallowed characters in place of the help", () => {
    const container = mount("bad\tname", MAP_NAME_RULE, "edit-display-name-help");

    expect(container.querySelector(".help.is-danger")?.getAttribute("data-l10n-id")).toBe(
      "error-map-name-invalid-chars"
    );
    expect(container.querySelector('[data-l10n-id="edit-display-name-help"]')).toBeNull();
  });

  it("shows the help but no error for a blank value", () => {
    const container = mount("", MAP_NAME_RULE, "edit-display-name-help");

    expect(container.querySelector(".help.is-danger")).toBeNull();
    expect(container.querySelector('[data-l10n-id="edit-display-name-help"]')).not.toBeNull();
  });

  it("lets the browser pick the direction from the value", () => {
    const container = mount("محمد", DISPLAY_NAME_RULE);

    expect(container.querySelector("input")?.getAttribute("dir")).toBe("auto");
  });

  it("passes the other attributes, the ref and the handlers to the input", () => {
    let ref: HTMLInputElement | undefined;
    const keys: string[] = [];
    const inputs: string[] = [];
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <CountedTextField
          rule={MAP_NAME_RULE}
          value="Nauvis"
          onInput={(value) => inputs.push(value)}
          id="map_name"
          ref={(el) => {
            ref = el;
          }}
          onKeyDown={(e) => keys.push(e.key)}
        />
      ),
      container
    );
    const input = container.querySelector("input")!;

    input.dispatchEvent(new KeyboardEvent("keydown", { key: "Enter", bubbles: true }));
    input.value = "Gleba";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    expect(ref).toBe(input);
    expect(input.id).toBe("map_name");
    expect(keys).toEqual(["Enter"]);
    expect(inputs).toEqual(["Gleba"]);
  });

  it("floats the error when asked to", () => {
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <CountedTextField rule={MAP_NAME_RULE} value={"bad\tname"} onInput={() => undefined} errorPlacement="overlay" />
      ),
      container
    );

    expect(container.querySelector(".help.is-danger")?.classList.contains("is-floating")).toBe(true);
  });

  it("keeps the error in the flow by default", () => {
    const container = mount("bad\tname");

    expect(container.querySelector(".help.is-danger")?.classList.contains("is-floating")).toBe(false);
  });

  it("marks the input invalid and describes it by the error", () => {
    const container = mount("bad\tname", MAP_NAME_RULE, "edit-display-name-help");
    const input = container.querySelector("input")!;
    const error = container.querySelector<HTMLElement>(".help.is-danger")!;

    expect(input.getAttribute("aria-invalid")).toBe("true");
    expect(input.classList.contains("is-danger")).toBe(true);
    expect(error.id).not.toBe("");
    expect(input.getAttribute("aria-describedby")).toBe(error.id);
  });

  it("describes a valid input by the help", () => {
    const container = mount("Nauvis", MAP_NAME_RULE, "edit-display-name-help");
    const input = container.querySelector("input")!;
    const help = container.querySelector<HTMLElement>('[data-l10n-id="edit-display-name-help"]')!;

    expect(input.hasAttribute("aria-invalid")).toBe(false);
    expect(input.classList.contains("is-danger")).toBe(false);
    expect(input.getAttribute("aria-describedby")).toBe(help.id);
  });

  it("does not mark a blank input invalid", () => {
    const container = mount("", MAP_NAME_RULE);
    const input = container.querySelector("input")!;

    expect(input.hasAttribute("aria-invalid")).toBe(false);
    expect(input.hasAttribute("aria-describedby")).toBe(false);
  });

  it("gives each field its own description id", () => {
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <>
          <CountedTextField rule={MAP_NAME_RULE} value="a" onInput={() => undefined} help="edit-display-name-help" />
          <CountedTextField rule={MAP_NAME_RULE} value="b" onInput={() => undefined} help="edit-display-name-help" />
        </>
      ),
      container
    );
    const [first, second] = [...container.querySelectorAll("input")].map((input) =>
      input.getAttribute("aria-describedby")
    );

    expect(first).not.toBe(second);
  });
});
