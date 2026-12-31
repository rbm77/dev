"use client";

import { ComboboxField } from "@/components/forms/combobox-field";
import { DateField, MoneyField, TextField } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import { todayIso } from "@/lib/dates";
import { LIMITS } from "@/lib/db-limits";
import { DEFAULT_SEARCH_BY } from "@/lib/enums";
import { createPayment, updatePayment } from "../actions";
import { paymentSchema, type PaymentFormValues } from "../schema";
import type { Payment } from "../types";

type PaymentFormProps = {
  payment?: Payment;
  studentLabel?: string;
  /** Student preselected from another page (?studentId=). */
  presetStudent?: { id: number; label: string };
  readOnly?: boolean;
};

export function PaymentForm({ payment, studentLabel, presetStudent, readOnly = false }: PaymentFormProps) {
  const router = useAppRouter();
  const { control, onSubmit, busy } = useActionForm<PaymentFormValues>({
    schema: paymentSchema,
    defaultValues: {
      studentId: payment ? String(payment.studentId) : presetStudent ? String(presetStudent.id) : "",
      date: payment ? (payment.date ?? "") : todayIso(),
      amount: payment ? String(payment.amount) : "",
      receiptReference: payment?.receiptReference ?? "",
    },
    submit: (values) => (payment ? updatePayment(payment.id, values) : createPayment(values)),
    successMessage: payment ? "Pago actualizado." : "Pago registrado.",
    onSuccess: () => {
      if (!payment) router.push("/payments");
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="min-w-0">
        <FormSection title="Datos del pago">
          <ComboboxField
            control={control}
            name="studentId"
            label="Estudiante"
            required
            endpoint="/api/lookups/students"
            initialLabel={studentLabel ?? presetStudent?.label}
            placeholder="Buscar estudiante…"
            defaultSearchBy={DEFAULT_SEARCH_BY.students}
            disabled={readOnly}
            className="md:col-span-2"
          />
          <MoneyField control={control} name="amount" label="Monto (₡)" required />
          <DateField control={control} name="date" label="Fecha del pago" required />
          <TextField
            control={control}
            name="receiptReference"
            label="Referencia del comprobante"
            maxLength={LIMITS.payment.receiptReference}
            description="Opcional. Número de comprobante o transferencia, solo letras y números. Si se indica, debe ser único."
            className="md:col-span-2"
          />
        </FormSection>
      </fieldset>
      {!readOnly && <FormActions busy={busy} submitLabel={payment ? "Guardar cambios" : "Registrar pago"} cancelHref="/payments" />}
    </form>
  );
}
