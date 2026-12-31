"use client";

import { useState } from "react";
import { Pencil, QrCode } from "lucide-react";
import { toast } from "sonner";
import { IntegerField, PasswordField, SwitchField, TextField } from "@/components/forms/fields";
import { FormDialog } from "@/components/forms/form-dialog";
import { useActionForm } from "@/components/forms/use-action-form";
import { BusyLabel, useBusyAction } from "@/components/shared/busy";
import { CreateButton } from "@/components/shared/create-button";
import { DeleteButton } from "@/components/shared/delete-button";
import { RowAction } from "@/components/shared/row-action";
import { LIMITS } from "@/lib/db-limits";
import {
  createSmsDevice,
  deleteEmailAccount,
  deleteEmailSender,
  deleteSmsDevice,
  deleteWhatsAppAccount,
  generateSmsDeviceLinkCode,
  saveEmailAccount,
  saveEmailSender,
  saveWhatsAppAccount,
  updateSmsDevice,
} from "../actions";
import {
  emailAccountSchema,
  emailSenderSchema,
  smsDeviceSchema,
  smsDeviceUpdateSchema,
  whatsAppAccountSchema,
  type EmailAccountFormValues,
  type EmailSenderFormValues,
  type SmsDeviceFormValues,
  type SmsDeviceUpdateFormValues,
  type WhatsAppAccountFormValues,
} from "../schema";
import { cn } from "@/lib/utils";
import type { EmailAccount, EmailSender, SmsDevice, SmsDeviceLinkCode, WhatsAppAccount } from "../types";
import { linkCodeActionLabel, SmsDeviceCodeDialog } from "./sms-device-code-dialog";

type DialogProps<T> = { item?: T; open: boolean; onOpenChange: (open: boolean) => void };

// ---------------------------------------------------------------- e-mail accounts

function EmailAccountDialog({ item, open, onOpenChange }: DialogProps<EmailAccount>) {
  const defaults: EmailAccountFormValues = {
    emailAddress: item?.emailAddress ?? "",
    appPassword: "",
    imapHost: item?.imapHost ?? "imap.gmail.com",
    imapPort: item ? String(item.imapPort) : "993",
    isActive: item?.isActive ?? true,
  };
  const { form, control, onSubmit, busy } = useActionForm<EmailAccountFormValues>({
    schema: emailAccountSchema,
    defaultValues: defaults,
    submit: (values) => saveEmailAccount(item?.id ?? null, values),
    successMessage: item ? "Cuenta de correo actualizada." : "Cuenta de correo agregada.",
    onSuccess: () => {
      onOpenChange(false);
      // Never keep the secret in the form after saving.
      form.reset(item ? { ...form.getValues(), appPassword: "" } : defaults);
    },
  });

  return (
    <FormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={item ? "Editar cuenta de correo" : "Nueva cuenta de correo"}
      description="Buzón que el sistema revisa para leer las notificaciones de pago del banco."
      onSubmit={onSubmit}
      busy={busy}
    >
      <TextField
        control={control}
        name="emailAddress"
        label="Correo electrónico"
        type="email"
        inputMode="email"
        required
        maxLength={LIMITS.emailAccount.emailAddress}
        autoComplete="off"
      />
      <PasswordField
        control={control}
        name="appPassword"
        label="Contraseña de aplicación"
        required
        maxLength={LIMITS.emailAccount.appPassword}
        description={
          item
            ? "Por seguridad no se muestra la actual: vuelve a ingresarla para guardar los cambios."
            : "Genérala en la configuración de seguridad de la cuenta de correo."
        }
      />
      <div className="grid gap-5 sm:grid-cols-[1fr_8rem]">
        <TextField control={control} name="imapHost" label="Servidor IMAP" required maxLength={LIMITS.emailAccount.imapHost} />
        <IntegerField control={control} name="imapPort" label="Puerto" required />
      </div>
      <SwitchField control={control} name="isActive" label="Cuenta activa" description="Solo se revisan las cuentas activas." />
    </FormDialog>
  );
}

export function CreateEmailAccountButton() {
  const [open, setOpen] = useState(false);
  return (
    <>
      <CreateButton label="Nueva cuenta de correo" onClick={() => setOpen(true)} />
      <EmailAccountDialog open={open} onOpenChange={setOpen} />
    </>
  );
}

export function EmailAccountRowActions({ item }: { item: EmailAccount }) {
  const [open, setOpen] = useState(false);
  const name = item.emailAddress ?? `#${item.id}`;
  return (
    <>
      <RowAction icon={Pencil} label={`Editar ${name}`} onClick={() => setOpen(true)} />
      <DeleteButton action={() => deleteEmailAccount(item.id)} entityLabel={`la cuenta ${name}`} compact />
      <EmailAccountDialog item={item} open={open} onOpenChange={setOpen} />
    </>
  );
}

// ---------------------------------------------------------------- e-mail senders

function EmailSenderDialog({ item, open, onOpenChange }: DialogProps<EmailSender>) {
  const defaults: EmailSenderFormValues = {
    senderAddress: item?.senderAddress ?? "",
    description: item?.description ?? "",
    isActive: item?.isActive ?? true,
  };
  const { form, control, onSubmit, busy } = useActionForm<EmailSenderFormValues>({
    schema: emailSenderSchema,
    defaultValues: defaults,
    submit: (values) => saveEmailSender(item?.id ?? null, values),
    successMessage: item ? "Remitente actualizado." : "Remitente agregado.",
    onSuccess: () => {
      onOpenChange(false);
      if (!item) form.reset(defaults);
    },
  });

  return (
    <FormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={item ? "Editar remitente" : "Nuevo remitente"}
      description="Solo se procesan los correos que llegan desde remitentes registrados (por ejemplo, el banco)."
      onSubmit={onSubmit}
      busy={busy}
    >
      <TextField
        control={control}
        name="senderAddress"
        label="Correo del remitente"
        type="email"
        inputMode="email"
        required
        maxLength={LIMITS.emailSender.senderAddress}
        autoComplete="off"
      />
      <TextField
        control={control}
        name="description"
        label="Descripción"
        maxLength={LIMITS.emailSender.description}
        placeholder="Ej.: Notificaciones del banco"
      />
      <SwitchField control={control} name="isActive" label="Remitente activo" />
    </FormDialog>
  );
}

export function CreateEmailSenderButton() {
  const [open, setOpen] = useState(false);
  return (
    <>
      <CreateButton label="Nuevo remitente" onClick={() => setOpen(true)} />
      <EmailSenderDialog open={open} onOpenChange={setOpen} />
    </>
  );
}

export function EmailSenderRowActions({ item }: { item: EmailSender }) {
  const [open, setOpen] = useState(false);
  const name = item.senderAddress ?? `#${item.id}`;
  return (
    <>
      <RowAction icon={Pencil} label={`Editar ${name}`} onClick={() => setOpen(true)} />
      <DeleteButton action={() => deleteEmailSender(item.id)} entityLabel={`el remitente ${name}`} compact />
      <EmailSenderDialog item={item} open={open} onOpenChange={setOpen} />
    </>
  );
}

// ---------------------------------------------------------------- WhatsApp accounts

function WhatsAppAccountDialog({ item, open, onOpenChange }: DialogProps<WhatsAppAccount>) {
  const defaults: WhatsAppAccountFormValues = {
    phoneNumberId: item?.phoneNumberId ?? "",
    accessToken: "",
    isActive: item?.isActive ?? true,
  };
  const { form, control, onSubmit, busy } = useActionForm<WhatsAppAccountFormValues>({
    schema: whatsAppAccountSchema,
    defaultValues: defaults,
    submit: (values) => saveWhatsAppAccount(item?.id ?? null, values),
    successMessage: item ? "Cuenta de WhatsApp actualizada." : "Cuenta de WhatsApp agregada.",
    onSuccess: () => {
      onOpenChange(false);
      // Never keep the secret in the form after saving.
      form.reset(item ? { ...form.getValues(), accessToken: "" } : defaults);
    },
  });

  return (
    <FormDialog
      open={open}
      onOpenChange={onOpenChange}
      title={item ? "Editar cuenta de WhatsApp" : "Nueva cuenta de WhatsApp"}
      description="Número de WhatsApp Business donde los encargados envían los comprobantes de pago."
      onSubmit={onSubmit}
      busy={busy}
    >
      <TextField
        control={control}
        name="phoneNumberId"
        label="Phone Number ID"
        inputMode="numeric"
        required
        maxLength={LIMITS.whatsappAccount.phoneNumberId}
        autoComplete="off"
        description="Identificador del número en Meta (WhatsApp Business Platform)."
      />
      <PasswordField
        control={control}
        name="accessToken"
        label="Token de acceso"
        required
        maxLength={LIMITS.whatsappAccount.accessToken}
        description={item ? "Por seguridad no se muestra el actual: vuelve a ingresarlo para guardar los cambios." : undefined}
      />
      <SwitchField control={control} name="isActive" label="Cuenta activa" />
    </FormDialog>
  );
}

export function CreateWhatsAppAccountButton() {
  const [open, setOpen] = useState(false);
  return (
    <>
      <CreateButton label="Nueva cuenta de WhatsApp" onClick={() => setOpen(true)} />
      <WhatsAppAccountDialog open={open} onOpenChange={setOpen} />
    </>
  );
}

export function WhatsAppAccountRowActions({ item }: { item: WhatsAppAccount }) {
  const [open, setOpen] = useState(false);
  const name = item.phoneNumberId ?? `#${item.id}`;
  return (
    <>
      <RowAction icon={Pencil} label={`Editar ${name}`} onClick={() => setOpen(true)} />
      <DeleteButton action={() => deleteWhatsAppAccount(item.id)} entityLabel={`la cuenta ${name}`} compact />
      <WhatsAppAccountDialog item={item} open={open} onOpenChange={setOpen} />
    </>
  );
}

// ---------------------------------------------------------------- SMS devices

const smsDeviceDescriptionProps = {
  name: "description",
  label: "Descripción",
  required: true,
  maxLength: LIMITS.smsDevice.description,
  placeholder: "Ej.: Teléfono de la oficina",
} as const;

export function CreateSmsDeviceButton() {
  const [open, setOpen] = useState(false);
  const [codeOpen, setCodeOpen] = useState(false);
  const [created, setCreated] = useState<{ code: SmsDeviceLinkCode; description: string } | null>(null);
  // No success message: the code dialog opens right after saving.
  const { form, control, onSubmit, busy } = useActionForm<SmsDeviceFormValues, SmsDeviceLinkCode>({
    schema: smsDeviceSchema,
    defaultValues: { description: "" },
    submit: createSmsDevice,
    onSuccess: (code) => {
      setCreated({ code, description: form.getValues("description").trim() });
      setOpen(false);
      setCodeOpen(true);
      form.reset();
    },
  });

  return (
    <>
      <CreateButton label="Nuevo dispositivo SMS" onClick={() => setOpen(true)} />
      <FormDialog
        open={open}
        onOpenChange={setOpen}
        title="Nuevo dispositivo SMS"
        description="Teléfono que reenvía al sistema los mensajes de pago del banco. Al guardar verás el código para vincularlo."
        onSubmit={onSubmit}
        busy={busy}
      >
        <TextField control={control} {...smsDeviceDescriptionProps} />
      </FormDialog>
      {created && (
        <SmsDeviceCodeDialog
          code={created.code}
          description={created.description}
          isLinked={false}
          open={codeOpen}
          onOpenChange={setCodeOpen}
        />
      )}
    </>
  );
}

function EditSmsDeviceDialog({ item, open, onOpenChange }: DialogProps<SmsDevice> & { item: SmsDevice }) {
  const { control, onSubmit, busy } = useActionForm<SmsDeviceUpdateFormValues>({
    schema: smsDeviceUpdateSchema,
    defaultValues: {
      description: item.description ?? "",
      // The API ignores it until the device is linked. If a phone was linked after this list loaded, true keeps it enabled.
      isEnabled: item.isLinked ? item.isEnabled : true,
    },
    submit: (values) => updateSmsDevice(item.id, values),
    successMessage: "Dispositivo SMS actualizado.",
    onSuccess: () => onOpenChange(false),
  });

  return (
    <FormDialog open={open} onOpenChange={onOpenChange} title="Editar dispositivo SMS" onSubmit={onSubmit} busy={busy}>
      <TextField control={control} {...smsDeviceDescriptionProps} />
      {item.isLinked && (
        <SwitchField
          control={control}
          name="isEnabled"
          label="Dispositivo activo"
          description="Un dispositivo inactivo deja de enviar. Después de activarlo de nuevo, usa «Generar acceso» para que el teléfono se reanude."
        />
      )}
    </FormDialog>
  );
}

export function SmsDeviceRowActions({ item }: { item: SmsDevice }) {
  const [editOpen, setEditOpen] = useState(false);
  const [codeOpen, setCodeOpen] = useState(false);
  const [code, setCode] = useState<SmsDeviceLinkCode | null>(null);
  const [generating, startGenerating] = useBusyAction();
  const name = item.description ?? `#${item.id}`;

  function generate() {
    startGenerating(async () => {
      const result = await generateSmsDeviceLinkCode(item.id);
      if (!result.ok) {
        toast.error(result.error);
        return;
      }
      setCode(result.data);
      setCodeOpen(true);
    });
  }

  return (
    <>
      {/* The buttons are only icons: the text takes their place while the code is generated. */}
      <div className="relative flex gap-[inherit]">
        <div className={cn("flex gap-[inherit]", generating && "opacity-0")}>
          <RowAction icon={QrCode} label={`${linkCodeActionLabel(item.isLinked)}: ${name}`} onClick={generate} />
          <RowAction icon={Pencil} label={`Editar ${name}`} onClick={() => setEditOpen(true)} />
          <DeleteButton action={() => deleteSmsDevice(item.id)} entityLabel={`el dispositivo ${name}`} compact />
        </div>
        {generating && (
          <span className="absolute inset-0 flex items-center justify-end pr-2 text-sm font-medium">
            <BusyLabel busy label="Generar" />
          </span>
        )}
      </div>
      <EditSmsDeviceDialog item={item} open={editOpen} onOpenChange={setEditOpen} />
      {code && (
        <SmsDeviceCodeDialog code={code} description={name} isLinked={item.isLinked} open={codeOpen} onOpenChange={setCodeOpen} />
      )}
    </>
  );
}
