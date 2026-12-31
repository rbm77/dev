import "server-only";

import { cache } from "react";
import { ApiError } from "@/lib/api";
import { verifySession } from "@/lib/session";
import { getOwnName } from "./api";
import { initialsOf } from "./initials";

// The top bar and the greeting do not wait longer than this for the name.
const MAX_WAIT_MS = 2000;

/**
 * Name and initials of the signed-in user, for the top bar and the greeting. It comes from the API and not from
 * the token, so a change in the profile shows at once. Without it, the username takes its place.
 */
export const getDisplayName = cache(async (): Promise<{ name: string; initials: string }> => {
  const { userId, username } = await verifySession();
  let timer: ReturnType<typeof setTimeout> | undefined;
  const limit = new Promise<null>((resolve) => {
    timer = setTimeout(() => resolve(null), MAX_WAIT_MS);
  });
  try {
    const own = await Promise.race([getOwnName(userId), limit]);
    return { name: own?.name?.trim() || username, initials: initialsOf({ ...own, username }) };
  } catch (error) {
    // Anything else is the redirect of an expired session.
    if (error instanceof ApiError) return { name: username, initials: initialsOf({ username }) };
    throw error;
  } finally {
    clearTimeout(timer);
  }
});
