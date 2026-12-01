import { getCurrentAuth } from "./api/client";

// The OmniAuth sign-in and linking forms post an authenticity token that belongs to the session. A
// token put into the page would be rejected once the session changes (for example after signing out
// in another tab), so the forms carry none and take the token of the current session right before
// they are sent. If it cannot be fetched, the form goes without one and OmniAuth answers with its
// failure page.
export const submitWithFreshToken = async (event: SubmitEvent): Promise<void> => {
  event.preventDefault();
  const form = event.currentTarget as HTMLFormElement;
  const { data } = await getCurrentAuth();
  const input = form.querySelector<HTMLInputElement>('input[name="authenticity_token"]');
  if (data && input) input.value = data.omniauth_token;
  form.submit();
};
