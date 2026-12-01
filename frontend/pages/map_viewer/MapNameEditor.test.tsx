import { afterEach, describe, expect, it, vi } from "vitest";
import { createSignal } from "solid-js";
import { render } from "@solidjs/web";
import { ToastProvider } from "../../contexts/ToastContext";
import { MapNameEditor } from "./MapNameEditor";

describe("MapNameEditor", () => {
  let dispose: (() => void) | undefined;

  afterEach(() => {
    dispose?.();
    document.body.innerHTML = "";
    vi.restoreAllMocks();
  });

  const mount = (canRename: boolean): HTMLElement => {
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <ToastProvider>
          <MapNameEditor ulid="01MAP" initialName="Nauvis" canRename={canRename} onSave={() => undefined} />
        </ToastProvider>
      ),
      container
    );
    return container;
  };

  it("offers the edit button when the map may be renamed", () => {
    const container = mount(true);

    expect(container.textContent).toContain("Nauvis");
    expect(container.querySelector('[data-l10n-id="map-name-edit-button"]')).not.toBeNull();
  });

  it("shows the name without the edit button when the map may not be renamed", () => {
    const container = mount(false);

    expect(container.textContent).toContain("Nauvis");
    expect(container.querySelector('[data-l10n-id="map-name-edit-button"]')).toBeNull();
  });

  it("stops editing when the map may no longer be renamed", async () => {
    const [canRename, setCanRename] = createSignal(true);
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <ToastProvider>
          <MapNameEditor ulid="01MAP" initialName="Nauvis" canRename={canRename()} onSave={() => undefined} />
        </ToastProvider>
      ),
      container
    );
    container.querySelector<HTMLButtonElement>('[data-l10n-id="map-name-edit-button"]')?.click();
    await vi.waitFor(() => expect(container.querySelector("input")).not.toBeNull());

    setCanRename(false);

    await vi.waitFor(() => expect(container.querySelector("input")).toBeNull());
    expect(container.textContent).toContain("Nauvis");
  });

  it("disables saving a name with disallowed characters", async () => {
    const container = mount(true);
    container.querySelector<HTMLButtonElement>('[data-l10n-id="map-name-edit-button"]')?.click();
    await vi.waitFor(() => expect(container.querySelector("input")).not.toBeNull());
    const input = container.querySelector("input")!;

    input.value = "bad\tname";
    input.dispatchEvent(new Event("input", { bubbles: true }));

    await vi.waitFor(() =>
      expect(container.querySelector<HTMLButtonElement>('[data-l10n-id="map-name-save-button"]')?.disabled).toBe(true)
    );
    expect(container.querySelector(".help.is-danger")?.getAttribute("data-l10n-id")).toBe(
      "error-map-name-invalid-chars"
    );
  });

  const startEditing = async (): Promise<{ container: HTMLElement; input: HTMLInputElement }> => {
    const container = mount(true);
    container.querySelector<HTMLButtonElement>('[data-l10n-id="map-name-edit-button"]')?.click();
    await vi.waitFor(() => expect(container.querySelector("input")).not.toBeNull());
    return { container, input: container.querySelector("input")! };
  };

  const press = (input: HTMLInputElement, key: string, isComposing: boolean, keyCode = 0) =>
    input.dispatchEvent(new KeyboardEvent("keydown", { key, isComposing, keyCode, bubbles: true }));

  // Updates and the save request run asynchronously, so a check that nothing happened waits for them first.
  const settle = () => new Promise((resolve) => setTimeout(resolve, 0));

  it("does not save when Enter confirms an input method conversion", async () => {
    const fetchSpy = vi
      .spyOn(globalThis, "fetch")
      .mockResolvedValue(Response.json({ display_name: "Nauvis" }, { status: 200 }));
    const { input } = await startEditing();

    press(input, "Enter", true);
    await settle();
    expect(fetchSpy).not.toHaveBeenCalled();

    press(input, "Enter", false);
    await vi.waitFor(() => expect(fetchSpy).toHaveBeenCalledOnce());
  });

  it("keeps editing when Escape ends an input method composition", async () => {
    const { container, input } = await startEditing();

    press(input, "Escape", true);
    await settle();
    expect(container.querySelector("input")).not.toBeNull();

    press(input, "Escape", false);
    await vi.waitFor(() => expect(container.querySelector("input")).toBeNull());
  });

  it("does not save on the Enter that Safari sends after a conversion ends", async () => {
    const fetchSpy = vi
      .spyOn(globalThis, "fetch")
      .mockResolvedValue(Response.json({ display_name: "Nauvis" }, { status: 200 }));
    const { input } = await startEditing();

    press(input, "Enter", false, 229);
    await settle();

    expect(fetchSpy).not.toHaveBeenCalled();
  });
});
