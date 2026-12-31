"use client";

import { DateField, SelectField, TextareaField, type Option } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { useAppRouter } from "@/components/shared/navigation";
import { FormActions } from "@/components/shared/form-actions";
import type { Incident } from "@/features/catalogs/types";
import { todayIso } from "@/lib/dates";
import { LIMITS } from "@/lib/db-limits";
import { INCIDENT_TYPES } from "@/lib/enums";
import { NO_ENTITY } from "@/lib/validation";
import { createIncident, updateIncident } from "../actions";
import { incidentSchema, type IncidentFormValues } from "../schema";

type IncidentFormProps = {
  incident?: Incident;
  vehicleOptions: Option[];
  driverOptions: Option[];
  readOnly?: boolean;
};

const idValue = (id: number | undefined) => (id ? String(id) : NO_ENTITY);

export function IncidentForm({ incident, vehicleOptions, driverOptions, readOnly = false }: IncidentFormProps) {
  const router = useAppRouter();
  const { control, onSubmit, busy } = useActionForm<IncidentFormValues, unknown>({
    schema: incidentSchema,
    defaultValues: {
      // Incidents are usually registered the day they happen.
      date: incident ? (incident.date ?? "") : todayIso(),
      type: incident ? String(incident.type) : "",
      vehicleId: idValue(incident?.vehicleId),
      driverId: idValue(incident?.driverId),
      description: incident?.description ?? "",
      correctiveActions: incident?.correctiveActions ?? "",
    },
    submit: (values) => (incident ? updateIncident(incident.id, values) : createIncident(values)),
    successMessage: incident ? "Incidente actualizado." : "Incidente registrado.",
    onSuccess: () => {
      if (!incident) router.push("/incidents");
    },
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly} className="flex min-w-0 flex-col gap-6">
        <FormSection title="Qué pasó">
          <SelectField control={control} name="type" label="Tipo" required options={INCIDENT_TYPES} />
          <DateField control={control} name="date" label="Fecha" required />
          <TextareaField
            control={control}
            name="description"
            label="Descripción"
            maxLength={LIMITS.incident.description}
            className="md:col-span-2"
          />
        </FormSection>
        <FormSection title="Vehículo y conductor" description="Déjalos sin elegir si el incidente no los involucra.">
          <SelectField control={control} name="vehicleId" label="Vehículo" options={[{ value: NO_ENTITY, label: "Sin vehículo" }, ...vehicleOptions]} />
          <SelectField control={control} name="driverId" label="Conductor" options={[{ value: NO_ENTITY, label: "Sin conductor" }, ...driverOptions]} />
        </FormSection>
        <FormSection title="Seguimiento" description="Opcional. Puedes anotarlo más adelante." narrow>
          <TextareaField
            control={control}
            name="correctiveActions"
            label="Acciones correctivas"
            maxLength={LIMITS.incident.correctiveActions}
          />
        </FormSection>
      </fieldset>
      {!readOnly && (
        <FormActions busy={busy} submitLabel={incident ? "Guardar cambios" : "Registrar incidente"} cancelHref="/incidents" />
      )}
    </form>
  );
}
