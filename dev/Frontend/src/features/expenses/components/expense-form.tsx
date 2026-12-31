"use client";

import type * as z from "zod";
import { DateField, IntegerField, MoneyField, SelectField, TextareaField, type Option } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import { todayIso } from "@/lib/dates";
import { LIMITS } from "@/lib/db-limits";
import { createExpense, updateExpense } from "../actions";
import { EXPENSE_KIND_INFO, type ExpenseKind } from "../kinds";
import { EXPENSE_SCHEMAS, type ExpenseFormValues } from "../schema";
import type { Expense } from "../types";

export type ExpenseOptions = {
  vehicles?: Option[];
  drivers?: Option[];
  maintenances?: Option[];
  employees?: Option[];
  incidents?: Option[];
};

type ExpenseFormProps = {
  kind: ExpenseKind;
  expense?: Expense;
  options: ExpenseOptions;
  /** Reference preselected from another page (e.g. ?maintenanceId=5). */
  presetReference?: Partial<Pick<ExpenseFormValues, "maintenanceId" | "employeeId" | "incidentId">>;
  readOnly?: boolean;
};

const text = (value: number | undefined) => (value ? String(value) : "");

export function ExpenseForm({ kind, expense, options, presetReference, readOnly = false }: ExpenseFormProps) {
  const router = useAppRouter();
  const listPath = `/expenses/${kind}`;
  const shortNoun = kind === "salary" ? "pago" : "gasto";
  const shortTitle = kind === "salary" ? "Pago" : "Gasto";
  const { control, onSubmit, busy } = useActionForm<ExpenseFormValues>({
    // Each kind validates only its own fields; the shared form type is a superset.
    schema: EXPENSE_SCHEMAS[kind] as unknown as z.ZodType<unknown, ExpenseFormValues>,
    defaultValues: {
      // Expenses are usually registered the day they are paid.
      date: expense ? (expense.date ?? "") : todayIso(),
      amount: expense ? String(expense.amount) : "",
      description: expense?.description ?? "",
      vehicleId: text(expense?.vehicleId),
      driverId: text(expense?.driverId),
      liters: text(expense?.liters),
      maintenanceId: text(expense?.maintenanceId) || (presetReference?.maintenanceId ?? ""),
      employeeId: text(expense?.employeeId) || (presetReference?.employeeId ?? ""),
      incidentId: text(expense?.incidentId) || (presetReference?.incidentId ?? ""),
    },
    submit: (values) => (expense ? updateExpense(kind, expense.id, values) : createExpense(kind, values)),
    successMessage: `${shortTitle} ${expense ? "actualizado" : "registrado"}.`,
    onSuccess: () => {
      if (!expense) router.push(listPath);
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="flex min-w-0 flex-col gap-6">
        <FormSection title={`Datos del ${EXPENSE_KIND_INFO[kind].noun}`}>
          <MoneyField control={control} name="amount" label="Monto (₡)" required />
          <DateField control={control} name="date" label="Fecha" required />

          {kind === "fuel" && <IntegerField control={control} name="liters" label="Litros" required />}
          {kind === "maintenance" && (
            <SelectField control={control} name="maintenanceId" label="Mantenimiento" required options={options.maintenances ?? []} className="md:col-span-2" />
          )}
          {kind === "salary" && (
            <SelectField control={control} name="employeeId" label="Empleado" required options={options.employees ?? []} className="md:col-span-2" />
          )}
          {kind === "incident" && (
            <SelectField control={control} name="incidentId" label="Incidente" required options={options.incidents ?? []} className="md:col-span-2" />
          )}

          <TextareaField
            control={control}
            name="description"
            label="Descripción"
            maxLength={LIMITS.expense.description}
            className="md:col-span-2"
          />
        </FormSection>
        {kind === "fuel" && (
          <FormSection title="Vehículo y conductor">
            <SelectField control={control} name="vehicleId" label="Vehículo" required options={options.vehicles ?? []} />
            <SelectField control={control} name="driverId" label="Conductor" required options={options.drivers ?? []} />
          </FormSection>
        )}
      </fieldset>
      {!readOnly && (
        <FormActions busy={busy} submitLabel={expense ? "Guardar cambios" : `Registrar ${shortNoun}`} cancelHref={listPath} />
      )}
    </form>
  );
}
