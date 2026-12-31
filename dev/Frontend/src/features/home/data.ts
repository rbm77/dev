import "server-only";

import { cache } from "react";
import { getVehiclePlates, labelOf } from "@/features/catalogs/lookups";
import { getCustomTransport, listPendingCustomTransports } from "@/features/custom-transports/api";
import { getMaintenance, listPendingMaintenances } from "@/features/maintenances/api";
import { listDebtors, listPaymentRequests, listPayments } from "@/features/payments/api";
import type { Payment } from "@/features/payments/types";
import { ApiError } from "@/lib/api";
import { addDays, addMonths, daysBetween, formatDayAndMonth, formatMonth, formatWeekday, todayIso } from "@/lib/dates";
import { maintenanceTypeLabel } from "@/lib/enums";
import { can, type Permission } from "@/lib/permissions";
import { visiblePending, type PendingKey } from "./blocks";
import { formatWholeMoney } from "./money";

/** Result of a request, or null when the API fails: the rest of the page is still shown. */
async function orNull<T>(request: Promise<T>): Promise<T | null> {
  try {
    return await request;
  } catch (error) {
    if (error instanceof ApiError) {
      return null;
    }
    throw error;
  }
}

// The pending cards and the next days use the same lists: they are requested once per page.
// They come sorted by date, with the overdue ones first.
const SCHEDULED = { page: 1, pageSize: 200 };
const getMaintenances = cache(() => orNull(listPendingMaintenances(SCHEDULED)));
const getTransports = cache(() => orNull(listPendingCustomTransports(SCHEDULED)));

/* ---------- Pending cards ---------- */

export type PendingCard = { key: PendingKey; label: string; detail: string; href: string; count: number };

type PendingDefinition = Omit<PendingCard, "key" | "detail" | "count"> & {
  load: () => Promise<Pick<PendingCard, "detail" | "count"> | null>;
};

/** "hoy", "mañana", "ayer", "el sábado 9" within a week or "el 9 de febrero". */
function relativeDay(date: string): string {
  const days = daysBetween(todayIso(), date);
  if (days === 0) {
    return "hoy";
  }
  if (Math.abs(days) === 1) {
    return days === 1 ? "mañana" : "ayer";
  }
  return Math.abs(days) < 7
    ? `el ${formatWeekday(date).toLowerCase()} ${Number(date.slice(8))}`
    : `el ${formatDayAndMonth(date)}`;
}

async function loadPaymentRequests() {
  // The oldest one comes first.
  const page = await orNull(listPaymentRequests({ isValidated: false, page: 1, pageSize: 1 }));
  const oldest = page?.items[0]?.requestedAt?.slice(0, 10);
  return (
    page && {
      count: page.totalCount,
      detail:
        page.totalCount === 0 ? "Todo está revisado" : oldest ? `La más antigua llegó ${relativeDay(oldest)}` : "Comprobantes recibidos",
    }
  );
}

/** Far more students than a company has: the total debt is added from a single request. */
const ALL_DEBTORS = 5000;

async function loadDebtors() {
  const page = await orNull(listDebtors({ isActive: true, page: 1, pageSize: ALL_DEBTORS }));
  if (!page) {
    return null;
  }
  const debt = page.items.reduce((total, debtor) => total + debtor.dueAmount, 0);
  const complete = page.items.length === page.totalCount;
  return {
    count: page.totalCount,
    detail: page.totalCount === 0 ? "Todos están al día" : complete ? `Deben ${formatWholeMoney(debt)}` : "Activos con saldo pendiente",
  };
}

/** The overdue ones matter first; without them, when the next one is. */
function describeScheduled(page: { items: { scheduledDate?: string }[]; totalCount: number } | null) {
  if (!page) {
    return null;
  }
  const today = todayIso();
  const dates = page.items.flatMap((item) => item.scheduledDate ?? []);
  const overdue = dates.filter((date) => date < today).length;
  const next = dates.find((date) => date >= today);
  let detail = "Nada programado";
  if (overdue > 0) {
    detail = overdue === 1 ? "1 está atrasado" : `${overdue} están atrasados`;
  } else if (next) {
    detail = `El próximo es ${relativeDay(next)}`;
  } else if (page.totalCount > 0) {
    detail = "Aún no realizados";
  }
  return { count: page.totalCount, detail };
}

const PENDING: Record<PendingKey, PendingDefinition> = {
  "payment-requests": {
    label: "Solicitudes por validar",
    href: "/payment-requests?isValidated=false",
    load: loadPaymentRequests,
  },
  debtors: {
    label: "Estudiantes con deuda",
    href: "/debtors?isActive=true",
    load: loadDebtors,
  },
  maintenances: {
    label: "Mantenimientos",
    href: "/maintenances",
    load: async () => describeScheduled(await getMaintenances()),
  },
  "custom-transports": {
    label: "Transportes especiales",
    href: "/custom-transports",
    load: async () => describeScheduled(await getTransports()),
  },
};

/** What is waiting to be done, limited to what the user can read. The ones that fail are skipped. */
export async function getPendingCards(permissions: readonly Permission[]): Promise<PendingCard[]> {
  const cards = await Promise.all(
    visiblePending(permissions).map(async (key) => {
      const { label, href, load } = PENDING[key];
      const loaded = await load();
      return loaded && { key, label, href, ...loaded };
    }),
  );
  return cards.filter((card) => card !== null);
}

/* ---------- Collected in the last months ---------- */

export type MonthTotal = { month: string; amount: number };

const MONTHS = 6;
const PAYMENTS_PAGE = 2000;

/** Payments from a date on. The API sorts them by date, so they are read from the last page back. */
async function listPaymentsFrom(start: string): Promise<Payment[]> {
  const first = await listPayments({ page: 1, pageSize: PAYMENTS_PAGE });
  const payments: Payment[] = [];
  for (let page = Math.ceil(first.totalCount / PAYMENTS_PAGE); page >= 1; page--) {
    const { items } = page === 1 ? first : await listPayments({ page, pageSize: PAYMENTS_PAGE });
    payments.push(...items.filter((payment) => payment.date && payment.date >= start));
    if (items[0]?.date && items[0].date < start) {
      break;
    }
  }
  return payments;
}

/** Total of each of the last 6 months, the current one included; null when it could not be loaded. */
export async function getMonthlyIncome(): Promise<MonthTotal[] | null> {
  const thisMonth = `${todayIso().slice(0, 7)}-01`;
  const months = Array.from({ length: MONTHS }, (_, index) => addMonths(thisMonth, index + 1 - MONTHS));
  const payments = await orNull(listPaymentsFrom(months[0]));
  if (!payments) {
    return null;
  }
  const totals = new Map<string, number>();
  for (const { date = "", amount } of payments) {
    const month = date.slice(0, 7);
    totals.set(month, (totals.get(month) ?? 0) + amount);
  }
  return months.map((month) => ({ month: formatMonth(month), amount: totals.get(month.slice(0, 7)) ?? 0 }));
}

/* ---------- Next days ---------- */

export type AgendaItem = {
  key: string;
  kind: "maintenance" | "transport";
  date: string;
  title: string;
  detail: string;
  href: string;
};

const AGENDA_DAYS = 30;
const AGENDA_ITEMS = 3;

/** Next scheduled maintenances and special transports; null when none of them could be loaded. */
export async function getAgenda(permissions: readonly Permission[]): Promise<AgendaItem[] | null> {
  const [maintenances, transports] = await Promise.all([
    can(permissions, "MAINTENANCE", "READ") ? getMaintenances() : null,
    can(permissions, "CUSTOM_TRANSPORT", "READ") ? getTransports() : null,
  ]);
  if (!maintenances && !transports) {
    return null;
  }
  const today = todayIso();
  const last = addDays(today, AGENDA_DAYS - 1);
  const next = [
    ...(maintenances?.items ?? []).map((item) => ({ kind: "maintenance" as const, item })),
    ...(transports?.items ?? []).map((item) => ({ kind: "transport" as const, item })),
  ]
    .flatMap((entry) => (entry.item.scheduledDate ? { ...entry, date: entry.item.scheduledDate } : []))
    .filter(({ date }) => date >= today && date <= last)
    .sort((a, b) => a.date.localeCompare(b.date))
    .slice(0, AGENDA_ITEMS);

  // The lists do not bring the description.
  return Promise.all(
    next.map(async (entry): Promise<AgendaItem> => {
      const { id, vehicleId } = entry.item;
      if (entry.kind === "transport") {
        const transport = await orNull(getCustomTransport(id));
        const plates = transport?.description ? null : await getVehiclePlates();
        return {
          key: `transport-${id}`,
          kind: "transport",
          date: entry.date,
          title: transport?.description || `Vehículo ${labelOf(plates ?? new Map(), vehicleId)}`,
          detail: "Transporte especial",
          href: `/custom-transports/${id}`,
        };
      }
      const [maintenance, plates] = await Promise.all([orNull(getMaintenance(id)), getVehiclePlates()]);
      return {
        key: `maintenance-${id}`,
        kind: "maintenance",
        date: entry.date,
        title: maintenance?.description || `Mantenimiento ${maintenanceTypeLabel(entry.item.type).toLowerCase()}`,
        detail: plates.get(String(vehicleId)) ?? `Vehículo #${vehicleId}`,
        href: `/maintenances/${id}`,
      };
    }),
  );
}
