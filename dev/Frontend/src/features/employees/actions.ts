"use server";

import { revalidatePath } from "next/cache";
import type { ActionResult } from "@/lib/action-result";
import { ApiError } from "@/lib/api";
import { explainIdentityInUse, invalidInput, runAction } from "@/lib/actions";
import { authorize } from "@/lib/authorize";
import { parseId } from "@/lib/validation";
import * as api from "./api";
import { employeeSchema, salarySchema } from "./schema";

const INVALID_ID: ActionResult<never> = { ok: false, error: "Registro no válido." };

/** Backend text of the 409 for a driver with records (DriverInUseException.cs). */
const DRIVER_IN_USE_DETAIL = "The driver has associated records.";
const DRIVER_IN_USE =
  'No se puede quitar "Es conductor": tiene incidentes, gastos de combustible o transportes especiales registrados.';

/** Updating answers 409 for two reasons: the driver has records, or the identity document is already in use. */
function explainUpdateConflict(error: unknown): never {
  if (error instanceof ApiError && error.status === 409 && error.detail === DRIVER_IN_USE_DETAIL) {
    throw new ApiError(409, DRIVER_IN_USE, error.detail);
  }
  return explainIdentityInUse(error);
}

export async function createEmployee(input: unknown): Promise<ActionResult<number | null>> {
  const parsed = employeeSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("EMPLOYEE", "WRITE");
    const id = await api.createEmployee(parsed.data).catch(explainIdentityInUse);
    revalidatePath("/employees");
    return id;
  });
}

export async function updateEmployee(id: unknown, input: unknown): Promise<ActionResult> {
  const employeeId = parseId(id);
  if (!employeeId) return INVALID_ID;
  const parsed = employeeSchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("EMPLOYEE", "WRITE");
    await api.updateEmployee(employeeId, parsed.data).catch(explainUpdateConflict);
    revalidatePath("/employees");
    revalidatePath(`/employees/${employeeId}`);
  });
}

export async function deleteEmployee(id: unknown): Promise<ActionResult> {
  const employeeId = parseId(id);
  if (!employeeId) return INVALID_ID;

  return runAction(async () => {
    await authorize("EMPLOYEE", "WRITE");
    await api.deleteEmployee(employeeId);
    revalidatePath("/employees");
  });
}

export async function createSalary(employeeId: unknown, input: unknown): Promise<ActionResult> {
  const id = parseId(employeeId);
  if (!id) return INVALID_ID;
  const parsed = salarySchema.safeParse(input);
  if (!parsed.success) return invalidInput(parsed.error);

  return runAction(async () => {
    await authorize("SALARY", "WRITE");
    await api.createSalary(id, parsed.data);
    revalidatePath(`/employees/${id}`);
  });
}

export async function deleteSalary(employeeId: unknown, salaryId: unknown): Promise<ActionResult> {
  const id = parseId(employeeId);
  const salary = parseId(salaryId);
  if (!id || !salary) return INVALID_ID;

  return runAction(async () => {
    await authorize("SALARY", "WRITE");
    await api.deleteSalary(id, salary);
    revalidatePath(`/employees/${id}`);
  });
}
