"use client";

import { DateField, IntegerField, MoneyField } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import { createPaymentPeriodRequest, updatePaymentPeriodRequest } from "../actions";
import { paymentPeriodRequestSchema, type PaymentPeriodRequestFormValues } from "../schema";
import type { PaymentPeriodRequest } from "../types";

type Props = { request?: PaymentPeriodRequest; readOnly?: boolean };

export function PaymentPeriodRequestForm({ request, readOnly = false }: Props) {
  const router = useAppRouter();
  const { control, onSubmit, busy } = useActionForm<PaymentPeriodRequestFormValues, unknown>({
    schema: paymentPeriodRequestSchema,
    defaultValues: {
      amount: request ? String(request.amount) : "",
      startDate: request?.startDate ?? "",
      daysToNextPayment: request ? String(request.daysToNextPayment) : "30",
    },
    submit: (values) => (request ? updatePaymentPeriodRequest(request.id, values) : createPaymentPeriodRequest(values)),
    successMessage: request ? "Configuración actualizada." : "Configuración de cobro creada.",
    onSuccess: (id) => {
      if (!request) router.push(typeof id === "number" ? `/payment-periods/${id}` : "/payment-periods");
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="min-w-0">
        <FormSection
          title="Monto y frecuencia"
          description="A partir de la fecha de inicio, el sistema genera una fecha de cobro cada cierto número de días."
        >
          <MoneyField control={control} name="amount" label="Monto por periodo (₡)" required />
          <IntegerField
            control={control}
            name="daysToNextPayment"
            label="Días entre cobros"
            required
            description="Por ejemplo: 30 para cobro mensual, 15 para quincenal."
          />
          <DateField control={control} name="startDate" label="Fecha de inicio" required />
        </FormSection>
      </fieldset>
      {!readOnly && (
        <FormActions busy={busy} submitLabel={request ? "Guardar cambios" : "Crear configuración"} cancelHref="/payment-periods" />
      )}
    </form>
  );
}
