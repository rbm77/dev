import "server-only";

import { ApiError } from "@/lib/api";
import { verifySession } from "@/lib/session";
import { withTimeLimit } from "@/lib/time-limit";
import { getOwnCompanyName } from "./api";

// The top bar and the menu do not wait longer than this for the name.
const MAX_WAIT_MS = 2000;

/** Name of the company of the signed-in user. Without it, the brand shows the name of the application. */
export async function getCompanyName(): Promise<string | undefined> {
  const { companyId } = await verifySession();
  try {
    const company = await withTimeLimit(getOwnCompanyName(companyId), MAX_WAIT_MS);
    return company?.name?.trim() || undefined;
  } catch (error) {
    // Anything else is the redirect of an expired session.
    if (error instanceof ApiError) return undefined;
    throw error;
  }
}
