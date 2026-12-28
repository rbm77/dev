"use client";

import { useState } from "react";
import { Plus, Wallet } from "lucide-react";
import { MoneyField } from "@/components/forms/fields";
import { FormDialog } from "@/components/forms/form-dialog";
import { useActionForm } from "@/components/forms/use-action-form";
import { DeleteButton } from "@/components/shared/delete-button";
import { EmptyState } from "@/components/shared/empty-state";
import { DateText, Money } from "@/components/shared/formatted";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { formatMoney } from "@/lib/format";
import { createSalary, deleteSalary } from "../actions";
import { salarySchema, type SalaryFormValues } from "../schema";
import type { Salary } from "../types";

function AddSalaryDialog({ employeeId, open, onOpenChange }: { employeeId: number; open: boolean; onOpenChange: (open: boolean) => void }) {
  const { form, control, pending, onSubmit } = useActionForm<SalaryFormValues>({
    schema: salarySchema,
    defaultValues: { amount: "" },
    submit: (values) => createSalary(employeeId, values),
    successMessage: "Salario registrado.",
    onSuccess: () => {
      onOpenChange(false);
      form.reset();
    },
  });

  return (
    <FormDialog
      open={open}
      onOpenChange={onOpenChange}
      title="Nuevo salario"
      description="Rige desde hoy y reemplaza al salario vigente."
      onSubmit={onSubmit}
      pending={pending}
    >
      <MoneyField control={control} name="amount" label="Monto mensual (₡)" required />
    </FormDialog>
  );
}

type SalariesPanelProps = { employeeId: number; salaries: Salary[]; canWrite: boolean };

export function SalariesPanel({ employeeId, salaries, canWrite }: SalariesPanelProps) {
  const [open, setOpen] = useState(false);
  // Most recent first; the first one is the salary in force.
  const [current, ...previous] = [...salaries].sort((a, b) => (b.startDate ?? "").localeCompare(a.startDate ?? "") || b.id - a.id);

  const addButton = canWrite && (
    <Button onClick={() => setOpen(true)}>
      <Plus aria-hidden />
      Nuevo salario
    </Button>
  );
  const deleteButton = (salary: Salary) =>
    canWrite && (
      <DeleteButton
        action={() => deleteSalary(employeeId, salary.id)}
        entityLabel={`el salario de ${formatMoney(salary.amount)}`}
        compact
      />
    );

  return (
    <>
      {current ? (
        <div className="flex flex-col gap-6">
          <Card>
            <CardContent className="gap-4 sm:flex-row sm:items-center sm:justify-between">
              <div className="flex items-start justify-between gap-3">
                <div className="min-w-0">
                  <h2 className="text-sm text-muted-foreground">Salario vigente</h2>
                  <p className="font-heading text-3xl leading-tight font-bold">
                    <Money value={current.amount} />
                  </p>
                  <p className="mt-1 text-muted-foreground">
                    Desde el <DateText value={current.startDate} />
                  </p>
                </div>
                <div className="-mt-2 -mr-2 sm:hidden">{deleteButton(current)}</div>
              </div>
              {canWrite && (
                <div className="flex items-center gap-2 max-sm:*:flex-1">
                  {addButton}
                  <div className="max-sm:hidden">{deleteButton(current)}</div>
                </div>
              )}
            </CardContent>
          </Card>
          {previous.length > 0 && (
            <section aria-labelledby="previous-salaries">
              <h2 id="previous-salaries" className="mb-3 text-lg font-semibold">
                Salarios anteriores
              </h2>
              <ul className="divide-y rounded-xl border bg-card">
                {previous.map((salary) => (
                  <li key={salary.id} className="flex min-h-14 items-center justify-between gap-3 py-1.5 pr-2 pl-4 md:pl-6">
                    <span className="text-muted-foreground">
                      Desde el <DateText value={salary.startDate} />
                    </span>
                    <div className="flex items-center gap-1">
                      <Money value={salary.amount} className={canWrite ? "font-medium" : "pr-2 font-medium"} />
                      {deleteButton(salary)}
                    </div>
                  </li>
                ))}
              </ul>
            </section>
          )}
        </div>
      ) : (
        <EmptyState
          icon={Wallet}
          title="Sin salario registrado"
          description={canWrite ? "Registra el salario mensual de este empleado." : undefined}
          action={addButton}
        />
      )}
      {canWrite && <AddSalaryDialog employeeId={employeeId} open={open} onOpenChange={setOpen} />}
    </>
  );
}
