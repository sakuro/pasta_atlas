import { createSignal } from "solid-js";

// A request answered 401 means that the session no longer has a user, for example after signing
// out in another tab. The layout reads this counter to tell the user and to show the signed-out state.
const [sessionEnds, setSessionEnds] = createSignal(0);

export { sessionEnds };
export const notifySessionEnded = (): void => {
  setSessionEnds((n) => n + 1);
};
