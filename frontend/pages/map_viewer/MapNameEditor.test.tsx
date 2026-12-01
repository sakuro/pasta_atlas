import { afterEach, describe, expect, it } from "vitest";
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
});
