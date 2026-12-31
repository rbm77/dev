"use client";

import { DateField, SelectField, TextareaField, type Option } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import type { Maintenance } from "@/features/catalogs/types";
import { LIMITS } from "@/lib/db-limits";
import { MAINTENANCE_TYPES } from "@/lib/enums";
import { createMaintenance, updateMaintenance, updateUnscheduledMaintenance } from "../actions";
import { maintenanceSchema, unscheduledMaintenanceSchema, type MaintenanceFormValues } from "../schema";

type MaintenanceFormProps = { maintenance?: Maintenance; vehicleOptions: Option[]; readOnly?: boolean };

export function MaintenanceForm({ maintenance, vehicleOptions, readOnly = false }: MaintenanceFormProps) {
  const router = useAppRouter();
  // Records completed before the scheduled date was preserved have none to show or edit.
  const withoutSchedule = Boolean(maintenance?.completedDate && !maintenance.scheduledDate);
  const { control, onSubmit, busy } = useActionForm<MaintenanceFormValues, unknown>({
    schema: withoutSchedule ? unscheduledMaintenanceSchema : maintenanceSchema,
    defaultValues: {
      vehicleId: maintenance ? String(maintenance.vehicleId) : "",
      type: maintenance ? String(maintenance.type) : "",
      scheduledDate: maintenance?.scheduledDate ?? "",
      description: maintenance?.description ?? "",
    },
    submit: (values) => {
      if (!maintenance) return createMaintenance(values);
      return withoutSchedule ? updateUnscheduledMaintenance(maintenance.id, values) : updateMaintenance(maintenance.id, values);
    },
    successMessage: maintenance ? "Mantenimiento actualizado." : "Mantenimiento programado.",
    onSuccess: () => {
      if (!maintenance) router.push("/maintenances");
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="min-w-0">
        <FormSection title="Datos del mantenimiento">
          <SelectField
            control={control}
            name="vehicleId"
            label="Vehículo"
            required
            options={vehicleOptions}
            className="md:col-span-2"
          />
          <SelectField control={control} name="type" label="Tipo" required options={MAINTENANCE_TYPES} />
          {!withoutSchedule && <DateField control={control} name="scheduledDate" label="Fecha programada" required />}
          <TextareaField
            control={control}
            name="description"
            label="Descripción"
            maxLength={LIMITS.maintenance.description}
            className="md:col-span-2"
          />
        </FormSection>
      </fieldset>
      {!readOnly && (
        <FormActions busy={busy} submitLabel={maintenance ? "Guardar cambios" : "Programar mantenimiento"} cancelHref="/maintenances" />
      )}
    </form>
  );
}
