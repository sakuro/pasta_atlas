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
});
