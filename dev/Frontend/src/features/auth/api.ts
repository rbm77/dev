import "server-only";

import { ApiError, apiPostJson, apiSend } from "@/lib/api";

type Token = { authenticationToken?: string };

const NO_PERMISSIONS = "Tu usuario no tiene permisos para ingresar al sistema.";
const COMPANY_INACTIVE = "Tu empresa está inactiva.";
// Backend message sent with the 403 when the company is inactive (UsersController.Authenticate).
const COMPANY_INACTIVE_DETAIL = "Company is inactive.";

/**
 * POST /users/authenticate. Returns the JWT, or null for invalid credentials (401).
 * Throws ApiError(403) when the credentials are valid but the company is inactive
 * or the user's role has no permissions.
 */
export async function authenticate(credentials: { username: string; password: string }): Promise<string | null> {
  try {
    const { authenticationToken } = await apiPostJson<Token>("/users/authenticate", credentials, { auth: false });
    return authenticationToken ?? null;
  } catch (error) {
    if (error instanceof ApiError && error.status === 401) {
      return null;
    }
    if (error instanceof ApiError && error.status === 403) {
      throw new ApiError(403, error.detail === COMPANY_INACTIVE_DETAIL ? COMPANY_INACTIVE : NO_PERMISSIONS);
    }
    throw error;
  }
}

/** POST /users/reset-password. The API answers 202 whether or not the user exists. */
export async function requestPasswordReset(username: string): Promise<void> {
  await apiSend("POST", "/users/reset-password", { username }, { auth: false });
}
