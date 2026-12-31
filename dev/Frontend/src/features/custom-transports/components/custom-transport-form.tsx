"use client";

import { DateField, MoneyField, SelectField, TextareaField, type Option } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import { LIMITS } from "@/lib/db-limits";
import { createCustomTransport, updateCustomTransport, updateUnscheduledCustomTransport } from "../actions";
import { customTransportSchema, unscheduledCustomTransportSchema, type CustomTransportFormValues } from "../schema";
import type { CustomTransport } from "../types";

type CustomTransportFormProps = {
  transport?: CustomTransport;
  vehicleOptions: Option[];
  driverOptions: Option[];
  readOnly?: boolean;
};

export function CustomTransportForm({ transport, vehicleOptions, driverOptions, readOnly = false }: CustomTransportFormProps) {
  const router = useAppRouter();
  // Records completed before the scheduled date was preserved have none to show or edit.
  const withoutSchedule = Boolean(transport?.completedDate && !transport.scheduledDate);
  const { control, onSubmit, busy } = useActionForm<CustomTransportFormValues, unknown>({
    schema: withoutSchedule ? unscheduledCustomTransportSchema : customTransportSchema,
    defaultValues: {
      scheduledDate: transport?.scheduledDate ?? "",
      vehicleId: transport ? String(transport.vehicleId) : "",
      driverId: transport ? String(transport.driverId) : "",
      amount: transport ? String(transport.amount) : "",
      description: transport?.description ?? "",
    },
    submit: (values) => {
      if (!transport) return createCustomTransport(values);
      return withoutSchedule ? updateUnscheduledCustomTransport(transport.id, values) : updateCustomTransport(transport.id, values);
    },
    successMessage: transport ? "Transporte actualizado." : "Transporte programado.",
    onSuccess: () => {
      if (!transport) router.push("/custom-transports");
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="flex min-w-0 flex-col gap-6">
        <FormSection title="Servicio">
          <TextareaField
            control={control}
            name="description"
            label="Descripción"
            maxLength={LIMITS.customTransport.description}
            placeholder="Ej.: Excursión al museo"
            className="md:col-span-2"
          />
          {!withoutSchedule && <DateField control={control} name="scheduledDate" label="Fecha programada" required />}
          <MoneyField control={control} name="amount" label="Monto (₡)" required />
        </FormSection>
        <FormSection title="Vehículo y conductor">
          <SelectField control={control} name="vehicleId" label="Vehículo" required options={vehicleOptions} />
          <SelectField control={control} name="driverId" label="Conductor" required options={driverOptions} />
        </FormSection>
      </fieldset>
      {!readOnly && (
        <FormActions
          busy={busy}
          submitLabel={transport ? "Guardar cambios" : "Programar transporte"}
          cancelHref="/custom-transports"
        />
      )}
    </form>
  );
}
