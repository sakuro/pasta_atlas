import { client } from "./gen/client.gen";
import { notifySessionEnded } from "../session-events";

// requestMapDeletion is answered with a redirect; call it with fetch and redirect: "manual" instead (see MapViewer).
export * from "./gen";

export const csrfToken = (): string =>
  document.querySelector<HTMLMetaElement>('meta[name="csrf-token"]')?.content ?? "";

// Error bodies are not validated at runtime, and a status documented without a body makes the
// generated error type unknown, so the key of an { "error": "<key>" } body is read here.
export const errorKey = (error: unknown): string | undefined =>
  typeof error === "object" && error !== null && "error" in error && typeof error.error === "string"
    ? error.error
    : undefined;

// A 401 is told to the user once, by the layout (see session-events), so callers that show their own
// error skip it.
export const sessionEnded = (response: Response | undefined): boolean => response?.status === 401;

// The generated client sends relative URLs; a Request needs an absolute URL outside the browser (Vitest).
client.setConfig({ baseUrl: window.location.origin });

client.interceptors.request.use((request) => {
  request.headers.set("X-CSRF-Token", csrfToken());
  return request;
});

client.interceptors.response.use((response) => {
  if (response.status === 401) notifySessionEnded();
  return response;
});
