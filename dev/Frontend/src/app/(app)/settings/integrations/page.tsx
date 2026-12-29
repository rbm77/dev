import { Suspense } from "react";
import type { Metadata } from "next";
import { Mail, MessageCircle, Send, Smartphone } from "lucide-react";
import { EntityList } from "@/components/shared/entity-list";
import { FilterBar } from "@/components/shared/filter-bar";
import { DateText, DateTimeText } from "@/components/shared/formatted";
import { ListEmpty } from "@/components/shared/list-empty";
import { ResultsSkeleton } from "@/components/shared/list-skeleton";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { Pagination } from "@/components/shared/pagination";
import { ActiveBadge, StatusBadge } from "@/components/shared/status-badge";
import { TabLinks, type TabLink } from "@/components/shared/tab-links";
import { listEmailAccounts, listEmailSenders, listSmsDevices, listWhatsAppAccounts } from "@/features/integrations/api";
import { ChannelStatus } from "@/features/integrations/components/channel-status";
import {
  CreateEmailAccountButton,
  CreateEmailSenderButton,
  CreateSmsDeviceButton,
  CreateWhatsAppAccountButton,
  EmailAccountRowActions,
  EmailSenderRowActions,
  SmsDeviceRowActions,
  WhatsAppAccountRowActions,
} from "@/features/integrations/components/integration-dialogs";
import { Skeleton } from "@/components/ui/skeleton";
import { ACTIVE_FILTER_OPTIONS } from "@/lib/enums";
import { can, type Permission, type Resource } from "@/lib/permissions";
import { getBoolParam, getOptionParam, getPage, hasFilters, PAGE_SIZE, paramsKey, type SearchParams } from "@/lib/search-params";
import { verifySession } from "@/lib/session";

export const metadata: Metadata = { title: "Integraciones" };

const PATH = "/settings/integrations";
const TABS = [
  { value: "email", label: "Correo", resource: "EMAIL_ACCOUNT" },
  { value: "senders", label: "Remitentes", resource: "EMAIL_SENDER" },
  { value: "whatsapp", label: "WhatsApp", resource: "WHATSAPP_ACCOUNT" },
  { value: "sms", label: "Dispositivos SMS", resource: "SMS_DEVICE" },
] as const satisfies ReadonlyArray<{ value: string; label: string; resource: Resource }>;

type Tab = (typeof TABS)[number]["value"];

function visibleTabs(permissions: readonly Permission[]) {
  return TABS.filter((tab) => can(permissions, tab.resource, "READ"));
}

export default async function IntegrationsPage({ searchParams }: PageProps<"/settings/integrations">) {
  const session = await verifySession();
  const tabs = visibleTabs(session.permissions);
  if (tabs.length === 0) {
    return <NoAccess />;
  }
  const params = await searchParams;
  const requested = getOptionParam(params, "tab", tabs.map((tab) => tab.value));
  const current = tabs.find((tab) => tab.value === requested) ?? tabs[0];
  const active: Tab = current.value;
  const canWrite = can(session.permissions, current.resource, "WRITE");

  const links: TabLink[] = tabs.map((tab) => ({ value: tab.value, label: tab.label, href: `${PATH}?tab=${tab.value}` }));

  return (
    <>
      <PageHeader
        title="Integraciones"
        description="Canales por los que llegan los comprobantes de pago."
        actions={
          canWrite &&
          (active === "email" ? (
            <CreateEmailAccountButton />
          ) : active === "senders" ? (
            <CreateEmailSenderButton />
          ) : active === "whatsapp" ? (
            <CreateWhatsAppAccountButton />
          ) : (
            <CreateSmsDeviceButton />
          ))
        }
      />
      <Suspense fallback={<Skeleton className="mb-5 h-20 w-full rounded-xl" />}>
        <ChannelStatus permissions={session.permissions} />
      </Suspense>
      {links.length > 1 && <TabLinks tabs={links} active={active} label="Tipos de integración" />}
      <FilterBar fields={[{ type: "select", name: "isActive", label: "Estado", options: ACTIVE_FILTER_OPTIONS }]} />
      <Suspense key={paramsKey(params)} fallback={<ResultsSkeleton />}>
        {active === "email" ? (
          <EmailAccountsResults params={params} canWrite={canWrite} />
        ) : active === "senders" ? (
          <EmailSendersResults params={params} canWrite={canWrite} />
        ) : active === "whatsapp" ? (
          <WhatsAppAccountsResults params={params} canWrite={canWrite} />
        ) : (
          <SmsDevicesResults params={params} canWrite={canWrite} />
        )}
      </Suspense>
    </>
  );
}

type ResultsProps = { params: SearchParams; canWrite: boolean };

function filters(params: SearchParams) {
  return { isActive: getBoolParam(params, "isActive"), page: getPage(params), pageSize: PAGE_SIZE };
}

async function EmailAccountsResults({ params, canWrite }: ResultsProps) {
  const query = filters(params);
  const data = await listEmailAccounts(query);

  return (
    <>
      <EntityList
        rows={data.items}
        rowKey={(item) => item.id}
        caption="Cuentas de correo"
        columns={[
          { key: "email", header: "Correo", primary: true, cell: (item) => item.emailAddress ?? `#${item.id}` },
          { key: "server", mobile: "plain", header: "Servidor", cell: (item) => `${item.imapHost ?? "—"}:${item.imapPort}` },
          { key: "checked", header: "Última revisión", cell: (item) => <DateText value={item.lastCheckedAt} /> },
          { key: "status", mobile: "aside", header: "Estado", cell: (item) => <ActiveBadge active={item.isActive} feminine /> },
        ]}
        rowActions={canWrite ? (item) => <EmailAccountRowActions item={item} /> : undefined}
        empty={<ListEmpty filtered={hasFilters(params, ["isActive"])} icon={Mail} noun="cuentas de correo configuradas" />}
      />
      <Pagination page={query.page} pageSize={PAGE_SIZE} totalCount={data.totalCount} pathname={PATH} searchParams={params} />
    </>
  );
}

async function EmailSendersResults({ params, canWrite }: ResultsProps) {
  const query = filters(params);
  const data = await listEmailSenders(query);

  return (
    <>
      <EntityList
        rows={data.items}
        rowKey={(item) => item.id}
        caption="Remitentes de correo"
        columns={[
          { key: "sender", header: "Remitente", primary: true, cell: (item) => item.senderAddress ?? `#${item.id}` },
          { key: "description", mobile: "plain", header: "Descripción", cell: (item) => item.description ?? "—" },
          { key: "status", mobile: "aside", header: "Estado", cell: (item) => <ActiveBadge active={item.isActive} /> },
        ]}
        rowActions={canWrite ? (item) => <EmailSenderRowActions item={item} /> : undefined}
        empty={<ListEmpty filtered={hasFilters(params, ["isActive"])} icon={Send} noun="remitentes registrados" />}
      />
      <Pagination page={query.page} pageSize={PAGE_SIZE} totalCount={data.totalCount} pathname={PATH} searchParams={params} />
    </>
  );
}

async function WhatsAppAccountsResults({ params, canWrite }: ResultsProps) {
  const query = filters(params);
  const data = await listWhatsAppAccounts(query);

  return (
    <>
      <EntityList
        rows={data.items}
        rowKey={(item) => item.id}
        caption="Cuentas de WhatsApp"
        columns={[
          { key: "phone", header: "Identificador del número", primary: true, cell: (item) => item.phoneNumberId ?? `#${item.id}` },
          { key: "status", mobile: "aside", header: "Estado", cell: (item) => <ActiveBadge active={item.isActive} feminine /> },
        ]}
        rowActions={canWrite ? (item) => <WhatsAppAccountRowActions item={item} /> : undefined}
        empty={<ListEmpty filtered={hasFilters(params, ["isActive"])} icon={MessageCircle} noun="cuentas de WhatsApp configuradas" />}
      />
      <Pagination page={query.page} pageSize={PAGE_SIZE} totalCount={data.totalCount} pathname={PATH} searchParams={params} />
    </>
  );
}

async function SmsDevicesResults({ params, canWrite }: ResultsProps) {
  const query = filters(params);
  const data = await listSmsDevices(query);

  return (
    <>
      <EntityList
        rows={data.items}
        rowKey={(item) => item.id}
        caption="Dispositivos SMS"
        columns={[
          {
            key: "description",
            header: "Descripción",
            primary: true,
            // Wraps even without spaces, so a long text never pushes the actions out of the table.
            cell: (item) => <span className="inline-block min-w-32 whitespace-normal wrap-anywhere">{item.description ?? "—"}</span>,
          },
          { key: "id", header: "ID", cell: (item) => item.id },
          {
            key: "lastSms",
            header: "Último SMS",
            cell: (item) => (item.lastSmsAt ? <DateTimeText value={item.lastSmsAt} /> : "—"),
          },
          // Below the title on phones: the three actions already take the room next to it.
          {
            key: "status",
            mobile: "plain",
            header: "Estado",
            cell: (item) => (item.isLinked ? <ActiveBadge active={item.isEnabled} /> : <StatusBadge tone="warning">Por vincular</StatusBadge>),
          },
        ]}
        rowActions={canWrite ? (item) => <SmsDeviceRowActions item={item} /> : undefined}
        empty={<ListEmpty filtered={hasFilters(params, ["isActive"])} icon={Smartphone} noun="dispositivos SMS registrados" />}
      />
      <Pagination page={query.page} pageSize={PAGE_SIZE} totalCount={data.totalCount} pathname={PATH} searchParams={params} />
    </>
  );
}
