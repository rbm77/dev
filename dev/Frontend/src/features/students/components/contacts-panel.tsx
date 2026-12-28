"use client";

import { useState } from "react";
import { Pencil, Phone, Plus } from "lucide-react";
import { PhoneField, SwitchField, TextField } from "@/components/forms/fields";
import { FormDialog } from "@/components/forms/form-dialog";
import { useActionForm } from "@/components/forms/use-action-form";
import { DeleteButton } from "@/components/shared/delete-button";
import { EmptyState } from "@/components/shared/empty-state";
import { RowAction } from "@/components/shared/row-action";
import { ActiveBadge } from "@/components/shared/status-badge";
import { Button } from "@/components/ui/button";
import { LIMITS } from "@/lib/db-limits";
import { createContact, deleteContact, updateContact } from "../actions";
import { contactSchema, type ContactFormValues } from "../schema";
import type { Contact } from "../types";

type ContactDialogProps = {
  studentId: number;
  contact?: Contact;
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

function ContactDialog({ studentId, contact, open, onOpenChange }: ContactDialogProps) {
  const { form, control, pending, onSubmit } = useActionForm<ContactFormValues>({
    schema: contactSchema,
    defaultValues: {
      phoneNumber: contact?.phoneNumber ?? "",
      description: contact?.description ?? "",
      isActive: contact?.isActive ?? true,
    },
    submit: (values) => (contact ? updateContact(studentId, contact.id, values) : createContact(studentId, values)),
    successMessage: contact ? "Contacto actualizado." : "Contacto agregado.",
    onSuccess: () => {
      onOpenChange(false);
      if (!contact) form.reset();
    },
  });

  return (
    <FormDialog open={open} onOpenChange={onOpenChange} title={contact ? "Editar contacto" : "Nuevo contacto"} onSubmit={onSubmit} pending={pending}>
      <PhoneField
        control={control}
        name="phoneNumber"
        label="Teléfono"
        required
        maxLength={LIMITS.contact.phoneNumber}
      />
      <TextField
        control={control}
        name="description"
        label="Descripción"
        maxLength={LIMITS.contact.description}
        placeholder="Ej.: Madre, padre, encargado"
      />
      <SwitchField control={control} name="isActive" label="Contacto activo" />
    </FormDialog>
  );
}

function ContactActions({ studentId, contact }: { studentId: number; contact: Contact }) {
  const [open, setOpen] = useState(false);
  const label = contact.description ?? contact.phoneNumber ?? "este contacto";
  return (
    <>
      <RowAction icon={Pencil} label={`Editar ${label}`} onClick={() => setOpen(true)} />
      <DeleteButton action={() => deleteContact(studentId, contact.id)} entityLabel={`el contacto ${label}`} compact />
      <ContactDialog studentId={studentId} contact={contact} open={open} onOpenChange={setOpen} />
    </>
  );
}

export function ContactsPanel({ studentId, contacts, canWrite }: { studentId: number; contacts: Contact[]; canWrite: boolean }) {
  const [creating, setCreating] = useState(false);

  const addButton = canWrite && (
    <Button onClick={() => setCreating(true)}>
      <Plus aria-hidden />
      Agregar contacto
    </Button>
  );

  return (
    <>
      {contacts.length === 0 ? (
        <EmptyState
          icon={Phone}
          title="Sin contactos"
          description={
            canWrite ? "Agrega los teléfonos de los encargados del estudiante." : "Este estudiante no tiene teléfonos registrados."
          }
          action={addButton}
        />
      ) : (
        <div className="flex flex-col gap-4">
          <div className="flex min-h-10 items-center justify-between gap-3">
            <p className="text-muted-foreground">{contacts.length === 1 ? "1 contacto" : `${contacts.length} contactos`}</p>
            {addButton}
          </div>
          <ul className="grid gap-3 md:grid-cols-2">
            {contacts.map((contact) => (
              <li key={contact.id} className="flex flex-col justify-between gap-3 rounded-xl border bg-card p-4">
                <div className="flex items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-medium break-words">{contact.description ?? "Contacto"}</p>
                    <p className="text-muted-foreground tabular-nums">{contact.phoneNumber ?? "Sin teléfono"}</p>
                  </div>
                  {canWrite && (
                    <div className="-mt-2 -mr-2 flex shrink-0">
                      <ContactActions studentId={studentId} contact={contact} />
                    </div>
                  )}
                </div>
                <div className="flex items-center justify-between gap-3">
                  <ActiveBadge active={contact.isActive} />
                  {contact.phoneNumber && (
                    // Only useful on touch devices; computers show just the number.
                    <Button asChild variant="outline" className="pointer-fine:hidden">
                      <a href={`tel:${contact.phoneNumber}`} aria-label={`Llamar a ${contact.description ?? contact.phoneNumber}`}>
                        <Phone aria-hidden />
                        Llamar
                      </a>
                    </Button>
                  )}
                </div>
              </li>
            ))}
          </ul>
        </div>
      )}
      {canWrite && <ContactDialog studentId={studentId} open={creating} onOpenChange={setCreating} />}
    </>
  );
}
