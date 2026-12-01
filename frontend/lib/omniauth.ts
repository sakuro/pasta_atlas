import { getCurrentAuth } from "./api/client";

// The OmniAuth sign-in and linking forms post an authenticity token that belongs to the session.
// The page keeps the token it was rendered with, which is rejected once the session has changed (for
// example after signing out in another tab), so the token is replaced with a fresh one right before
// the form is sent. If the fresh token cannot be fetched, the form goes with the one it has.
export const submitWithFreshToken = async (event: SubmitEvent): Promise<void> => {
  event.preventDefault();
  const form = event.currentTarget as HTMLFormElement;
  const { data } = await getCurrentAuth();
  const input = form.querySelector<HTMLInputElement>('input[name="authenticity_token"]');
  if (data && input) input.value = data.omniauth_token;
  form.submit();
};
