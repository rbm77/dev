"use server";

import { revalidatePath } from "next/cache";
import type { ActionResult } from "@/lib/action-result";
import { invalidInput, runAction } from "@/lib/actions";
import { ApiError } from "@/lib/api";
import { authorize } from "@/lib/authorize";
import { formatDate } from "@/lib/dates";
import { parseId } from "@/lib/validation";
import * as api from "./api";
import { paymentPeriodRequestSchema } from "./schema";

const INVALID_ID: ActionResult<never> = { ok: false, error: "Registro no válido." };
const PATH = "/payment-periods";

export async function createPaymentPeriodRequest(input: unknown): Promise<ActionResult<number | null>> {
  const parsed = paymentPeriodRequestSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("PAYMENT_PERIOD", "WRITE");
    let id: Awaited<ReturnType<typeof api.createPaymentPeriodRequest>>;
    try {
      id = await api.createPaymentPeriodRequest(parsed.data);
    } catch (error) {
      // The API answers 400 without details when the start is not the last payment date.
      if (error instanceof ApiError && error.status === 400) {
        const lastDate = await api.getLastPaymentDate();
        if (lastDate && lastDate !== parsed.data.startDate) {
          const message = `La fecha de inicio debe ser la del último cobro generado: ${formatDate(lastDate)}.`;
          throw new ApiError(400, message, error.detail, { startDate: [message] });
        }
      }
      throw error;
    }
    revalidatePath(PATH);
    return id;
  });
}

export async function updatePaymentPeriodRequest(id: unknown, input: unknown): Promise<ActionResult> {
  const requestId = parseId(id);
  if (!requestId) return INVALID_ID;
  const parsed = paymentPeriodRequestSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("PAYMENT_PERIOD", "WRITE");
    try {
      await api.updatePaymentPeriodRequest(requestId, parsed.data);
    } catch (error) {
      // 404 also means the configuration already has periods or its start is not the last period date.
      if (error instanceof ApiError && error.status === 404) {
        throw new ApiError(
          404,
          "Solo se puede modificar una configuración sin fechas de cobro generadas, y su inicio debe ser la fecha del último cobro.",
        );
      }
      throw error;
    }
    revalidatePath(PATH);
    revalidatePath(`${PATH}/${requestId}`);
  });
}

export async function deletePaymentPeriodRequest(id: unknown): Promise<ActionResult> {
  const requestId = parseId(id);
  if (!requestId) return INVALID_ID;

  return runAction(async () => {
    await authorize("PAYMENT_PERIOD", "WRITE");
    await api.deletePaymentPeriodRequest(requestId);
    revalidatePath(PATH);
  });
}
