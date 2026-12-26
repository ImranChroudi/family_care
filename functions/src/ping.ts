import { HttpsError, onCall } from "firebase-functions/v2/https";

/**
 * Harmless signed-in check used by the temporary emulator check screen.
 * Returns `{ ok: true }` to any authenticated caller.
 */
export const ping = onCall((request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Authentication is required.");
  }

  return { ok: true };
});
