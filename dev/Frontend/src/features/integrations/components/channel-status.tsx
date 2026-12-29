import { Card, CardContent } from "@/components/ui/card";
import { StatusBadge } from "@/components/shared/status-badge";
import type { Paged } from "@/lib/api";
import { can, type Permission } from "@/lib/permissions";
import { listEmailAccounts, listEmailSenders, listSmsDevices, listWhatsAppAccounts } from "../api";

type Status = "active" | "inactive" | "missing";

const ONE = { page: 1, pageSize: 1 };

/** Only the totals are used, so one row per request is enough. */
async function statusOf(list: (filters: { isActive?: boolean } & typeof ONE) => Promise<Paged<unknown>>): Promise<Status> {
  const [active, all] = await Promise.all([list({ ...ONE, isActive: true }), list(ONE)]);
  return active.totalCount > 0 ? "active" : all.totalCount > 0 ? "inactive" : "missing";
}

function ChannelBadge({ status, plural = false }: { status: Status; plural?: boolean }) {
  if (status === "missing") {
    return <StatusBadge tone="warning">Por agregar</StatusBadge>;
  }
  const label = status === "active" ? "Activ" : "Inactiv";
  return <StatusBadge tone={status === "active" ? "success" : "neutral"}>{`${label}${plural ? "os" : "o"}`}</StatusBadge>;
}

/** Whether each channel is ready to receive receipts, above the tabs. Only the ones the user can see. */
export async function ChannelStatus({ permissions }: { permissions: readonly Permission[] }) {
  const [email, senders, whatsapp, smsDevices] = await Promise.all([
    can(permissions, "EMAIL_ACCOUNT", "READ") ? statusOf(listEmailAccounts) : null,
    can(permissions, "EMAIL_SENDER", "READ") ? statusOf(listEmailSenders) : null,
    can(permissions, "WHATSAPP_ACCOUNT", "READ") ? statusOf(listWhatsAppAccounts) : null,
    can(permissions, "SMS_DEVICE", "READ") ? statusOf(listSmsDevices) : null,
  ]);
  // The mail reader skips the companies without an active sender, and the other way around.
  const emailIncomplete = email !== null && senders !== null && (email === "active") !== (senders === "active");

  return (
    <Card className="mb-5">
      <CardContent className="gap-3">
        <dl className="grid grid-cols-2 gap-3 md:flex md:gap-x-10">
          {email && <Channel label="Correo" value={<ChannelBadge status={email} />} />}
          {senders && <Channel label="Remitentes" value={<ChannelBadge status={senders} plural />} />}
          {whatsapp && <Channel label="WhatsApp" value={<ChannelBadge status={whatsapp} />} />}
          {smsDevices && <Channel label="Dispositivos SMS" value={<ChannelBadge status={smsDevices} plural />} />}
        </dl>
        {emailIncomplete && (
          <p className="text-sm text-pretty text-muted-foreground">
            {email === "active"
              ? "Para leer los comprobantes del correo falta un remitente activo."
              : "Para leer los comprobantes del correo falta una cuenta de correo activa."}
          </p>
        )}
      </CardContent>
    </Card>
  );
}

function Channel({ label, value }: { label: string; value: React.ReactNode }) {
  return (
    <div className="min-w-0">
      <dt className="text-sm text-muted-foreground">{label}</dt>
      <dd className="mt-0.5">{value}</dd>
    </div>
  );
}
