"use client";

import { PhoneField, SwitchField, TextField } from "@/components/forms/fields";
import { FormSection } from "@/components/forms/form-section";
import { useActionForm } from "@/components/forms/use-action-form";
import { FormActions } from "@/components/shared/form-actions";
import { LIMITS } from "@/lib/db-limits";
import { saveCompany } from "../actions";
import { companySchema, type CompanyFormValues } from "../schema";
import type { Company } from "../types";

export function CompanyForm({ company, readOnly }: { company: Company; readOnly: boolean }) {
  const { control, pending, onSubmit } = useActionForm<CompanyFormValues>({
    schema: companySchema,
    defaultValues: {
      name: company.name ?? "",
      phoneNumber: company.phoneNumber ?? "",
      email: company.email ?? "",
      autoApprovalEnabled: company.autoApprovalEnabled,
    },
    submit: saveCompany,
    successMessage: "Datos de la empresa actualizados.",
  });

  return (
    <form onSubmit={onSubmit} noValidate>
      <fieldset disabled={readOnly || pending} className="flex min-w-0 flex-col gap-6">
        <FormSection title="Datos de la empresa" description="Nombre y medios de contacto.">
          <TextField control={control} name="name" label="Nombre" required maxLength={LIMITS.company.name} className="md:col-span-2" />
          <PhoneField
            control={control}
            name="phoneNumber"
            label="Teléfono"
            maxLength={LIMITS.company.phoneNumber}
          />
          <TextField
            control={control}
            name="email"
            label="Correo electrónico"
            type="email"
            inputMode="email"
            maxLength={LIMITS.company.email}
          />
        </FormSection>

        <FormSection
          title="Aprobación de pagos"
          description="Qué pasa después de validar una solicitud de pago."
          narrow
        >
          <SwitchField
            control={control}
            name="autoApprovalEnabled"
            label="Aprobación automática"
            description="Activada, el pago se registra solo al validar la solicitud. Desactivada, alguien debe aprobarla."
          />
        </FormSection>
      </fieldset>
      {!readOnly && <FormActions submitLabel="Guardar cambios" pending={pending} />}
    </form>
  );
}
