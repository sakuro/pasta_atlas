import { afterEach, describe, expect, it, vi } from "vitest";
import { render } from "@solidjs/web";
import { createRouter, memoryHistory } from "@solidjs/router";
import { AuthProvider } from "../contexts/AuthContext";
import { ToastProvider } from "../contexts/ToastContext";
import { UserPage } from "./UserPage";

// The page only needs the data-l10n-id attributes; loading the messages would fetch them after the test.
vi.mock("../lib/l10n", () => ({
  SUPPORTED_LOCALES: ["en"],
  l10n: { onChange: () => undefined, translateElements: async () => undefined },
  connectRoot: () => undefined,
  setLocale: () => undefined,
}));

const json = (body: unknown) =>
  new Response(JSON.stringify(body), { status: 200, headers: { "Content-Type": "application/json" } });

// Answers the requests the page makes: the current user, the shown user and their maps.
const stubApi = (manage: boolean) => {
  vi.stubGlobal("fetch", async (input: Request | string) => {
    const path = new URL(typeof input === "string" ? input : input.url, window.location.origin).pathname;
    switch (path) {
      case "/api/v1/auth/current":
        return json({ user: null, preferences: { locale: null, timezone: null, relative_timestamps: false } });
      case "/api/v1/users/wube":
        return json({ user: { name: "wube", display_name: "Wube", avatar_url: null }, permissions: { manage } });
      case "/api/v1/users/wube/maps":
        return json({ maps: [] });
      default:
        return new Response(null, { status: 404 });
    }
  });
};

describe("UserPage", () => {
  let dispose: (() => void) | undefined;

  afterEach(() => {
    dispose?.();
    document.body.innerHTML = "";
    vi.unstubAllGlobals();
  });

  const mount = (): HTMLElement => {
    const Router = createRouter({
      routes: [{ path: "/:at_user_name", component: UserPage }],
      history: memoryHistory("/@wube"),
    });
    const container = document.createElement("div");
    document.body.append(container);
    dispose = render(
      () => (
        <AuthProvider>
          <ToastProvider>
            <Router>{(props) => props.children}</Router>
          </ToastProvider>
        </AuthProvider>
      ),
      container
    );
    return container;
  };

  const tabIds = async (container: HTMLElement): Promise<string[]> => {
    await vi.waitFor(() => expect(container.querySelector('[data-l10n-id="user-tab-maps"]')).not.toBeNull());
    return Array.from(
      container.querySelectorAll(".tabs [data-l10n-id]"),
      (el) => el.getAttribute("data-l10n-id") ?? ""
    );
  };

  it("shows every tab when the user may be managed", async () => {
    stubApi(true);

    expect(await tabIds(mount())).toEqual([
      "user-tab-maps",
      "user-tab-profile",
      "user-tab-preferences",
      "user-tab-credentials",
      "user-tab-danger",
    ]);
  });

  it("shows only the maps tab when the user may not be managed", async () => {
    stubApi(false);

    expect(await tabIds(mount())).toEqual(["user-tab-maps"]);
  });
});
