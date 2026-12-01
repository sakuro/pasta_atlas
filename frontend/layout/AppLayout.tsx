import { createEffect, createSignal, Show } from "solid-js";
import type { RouteSectionProps } from "@solidjs/router";
import { NavAuthMenu } from "../components/NavAuthMenu";
import { Spinner } from "../components/Spinner";
import { Footer } from "../components/Footer";
import { UploadModal } from "../components/upload_modal/UploadModal";
import { useAuth } from "../contexts/AuthContext";
import { useToast } from "../contexts/ToastContext";
import { sessionEnds } from "../lib/session-events";
import logoSrc from "../../app/assets/images/layer8.png";

export const AppLayout = (props: RouteSectionProps) => {
  const [menuActive, setMenuActive] = createSignal(false);
  const { currentUser, refetch } = useAuth();
  const { showToast } = useToast();
  const user = () => currentUser();

  createEffect(
    () => sessionEnds(),
    (count) => {
      if (count === 0) return;
      showToast("error-session-ended", "danger");
      refetch();
    }
  );

  return (
    <>
      <nav class="navbar" role="navigation" aria-label="main navigation">
        <div class="navbar-brand">
          <a class="navbar-item" href="/">
            <strong data-l10n-id="app-name" />
          </a>
          <div class="navbar-item">
            <Show when={user() !== undefined}>
              <UploadModal signedIn={user() !== null} />
            </Show>
          </div>
          <a
            role="button"
            class={["navbar-burger", { "is-active": menuActive() }]}
            aria-label="menu"
            aria-expanded={menuActive() ? "true" : "false"}
            onClick={() => setMenuActive((v) => !v)}
          >
            <span aria-hidden="true" />
            <span aria-hidden="true" />
            <span aria-hidden="true" />
            <span aria-hidden="true" />
          </a>
        </div>
        <div class={["navbar-menu", { "is-active": menuActive() }]}>
          <div class="navbar-end">
            <Show when={user() !== undefined}>
              <NavAuthMenu
                userName={user()?.name ?? ""}
                displayName={user()?.display_name ?? ""}
                avatarUrl={user()?.avatar_url ?? ""}
                userPath={user() ? `/@${user()!.name}` : ""}
                logoutPath="/auth/session"
                csrfToken={document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? ""}
                omniauthToken={document.querySelector<HTMLMetaElement>('meta[name="omniauth-token"]')?.content ?? ""}
              />
            </Show>
          </div>
        </div>
      </nav>
      <Show
        when={user() !== undefined}
        fallback={
          <div class="has-text-centered py-6">
            <Spinner size="large" />
          </div>
        }
      >
        {props.children}
      </Show>
      <footer class="footer">
        <Footer logoSrc={logoSrc} aboutPath="/about" privacyPolicyPath="/privacy" termsOfServicePath="/terms" />
      </footer>
    </>
  );
};
