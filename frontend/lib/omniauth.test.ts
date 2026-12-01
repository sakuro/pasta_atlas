import { afterEach, describe, expect, it, vi } from "vitest";
import { submitWithFreshToken } from "./omniauth";

const buildForm = (): HTMLFormElement => {
  const form = document.createElement("form");
  form.action = "/auth/github";
  form.method = "post";
  form.innerHTML = '<input type="hidden" name="authenticity_token" value="token-of-the-page">';
  document.body.append(form);
  return form;
};

const submitEvent = (form: HTMLFormElement): SubmitEvent => {
  const event = new SubmitEvent("submit", { cancelable: true });
  Object.defineProperty(event, "currentTarget", { value: form });
  return event;
};

describe("submitWithFreshToken", () => {
  afterEach(() => {
    vi.unstubAllGlobals();
    document.body.innerHTML = "";
  });

  it("sends the form with the token of the current session", async () => {
    vi.stubGlobal(
      "fetch",
      async () =>
        new Response(
          JSON.stringify({
            user: null,
            preferences: { locale: null, timezone: null, relative_timestamps: false },
            omniauth_token: "token-of-the-session",
          }),
          { status: 200, headers: { "Content-Type": "application/json" } }
        )
    );
    const form = buildForm();
    const submit = vi.spyOn(form, "submit").mockImplementation(() => undefined);
    const event = submitEvent(form);

    await submitWithFreshToken(event);

    expect(event.defaultPrevented).toBe(true);
    expect(form.querySelector<HTMLInputElement>("input")?.value).toBe("token-of-the-session");
    expect(submit).toHaveBeenCalledOnce();
  });

  it("sends the form with the token it has when no fresh one can be fetched", async () => {
    vi.stubGlobal("fetch", async () => {
      throw new TypeError("Failed to fetch");
    });
    const form = buildForm();
    const submit = vi.spyOn(form, "submit").mockImplementation(() => undefined);

    await submitWithFreshToken(submitEvent(form));

    expect(form.querySelector<HTMLInputElement>("input")?.value).toBe("token-of-the-page");
    expect(submit).toHaveBeenCalledOnce();
  });
});
