import { afterEach, describe, expect, it, vi } from "vitest";
import { render } from "@solidjs/web";
import { TimezoneSelect } from "./TimezoneSelect";

describe("TimezoneSelect", () => {
  let dispose: (() => void) | undefined;

  afterEach(() => {
    dispose?.();
    document.body.innerHTML = "";
    vi.useRealTimers();
  });

  const mount = (value: string | null, onChange: (value: string | null) => void = () => undefined): HTMLElement => {
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <TimezoneSelect
          id="timezone-select"
          name="timezone"
          identifiers={["Asia/Tokyo", "Europe/Prague", "Asia/Seoul", "UTC"]}
          value={value}
          onChange={onChange}
        />
      ),
      container
    );
    return container;
  };

  const clock = (container: HTMLElement): string | null => container.querySelector(".button.is-static")!.textContent;

  it("groups the timezones by region, with the ones without a region under Other", () => {
    const container = mount(null);
    const groups = [...container.querySelectorAll("optgroup")].map((group) => [
      group.label,
      [...group.querySelectorAll("option")].map((option) => option.value),
    ]);

    expect(groups).toEqual([
      ["Asia", ["Asia/Tokyo", "Asia/Seoul"]],
      ["Europe", ["Europe/Prague"]],
      ["Other", ["UTC"]],
    ]);
  });

  it("selects the browser timezone option for null and reports it as null", () => {
    const changes: (string | null)[] = [];
    const container = mount(null, (value) => changes.push(value));
    const select = container.querySelector("select")!;

    expect(select.value).toBe("");
    expect(select.name).toBe("timezone");

    select.value = "Asia/Tokyo";
    select.dispatchEvent(new Event("change", { bubbles: true }));
    select.value = "";
    select.dispatchEvent(new Event("change", { bubbles: true }));

    expect(changes).toEqual(["Asia/Tokyo", null]);
  });

  it("shows the current time in the selected timezone and keeps it current", async () => {
    vi.useFakeTimers({ toFake: ["Date", "setTimeout", "clearTimeout", "setInterval", "clearInterval"] });
    vi.setSystemTime(new Date("2026-12-01T00:30:15Z"));
    const container = mount("Asia/Tokyo");

    expect(clock(container)).toBe("09:30");

    await vi.advanceTimersByTimeAsync(45_000);
    expect(clock(container)).toBe("09:31");

    await vi.advanceTimersByTimeAsync(60_000);
    expect(clock(container)).toBe("09:32");
  });
});
