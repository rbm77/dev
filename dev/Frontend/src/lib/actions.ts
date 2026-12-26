import "server-only";

import { unstable_rethrow } from "next/navigation";
import * as z from "zod";
import type { ActionResult } from "@/lib/action-result";
import { ApiError } from "@/lib/api";
import { ERROR_MESSAGES } from "@/lib/errors";

/**
 * Runs the body of a Server Action and turns failures into an ActionResult.
 * Next.js control-flow errors (redirect, notFound) are rethrown untouched.
 */
export async function runAction<T>(body: () => Promise<T>): Promise<ActionResult<T>> {
  try {
    return { ok: true, data: await body() };
  } catch (error) {
    unstable_rethrow(error);
    if (error instanceof ApiError) {
      return { ok: false, error: error.message, fieldErrors: error.fieldErrors };
    }
    console.error("[action] unexpected error:", error);
    return { ok: false, error: ERROR_MESSAGES.server };
  }
}

const IDENTITY_IN_USE = "Esa identificación ya está registrada.";

/** The API answers 409 when the identity document already belongs to someone else in the company (users and employees, or students). */
export function explainIdentityInUse(error: unknown): never {
  if (error instanceof ApiError && error.status === 409) {
    throw new ApiError(409, IDENTITY_IN_USE, error.detail, { identityDocument: [IDENTITY_IN_USE] });
  }
  throw error;
}

/** Result for input that failed server-side validation. */
export function invalidInput(error: z.ZodError): ActionResult<never> {
  return {
    ok: false,
    error: ERROR_MESSAGES.badRequest,
    fieldErrors: z.flattenError(error).fieldErrors as Partial<Record<string, string[]>>,
  };
}
