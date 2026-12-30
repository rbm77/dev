import "server-only";

import { ApiError, apiGet, type Paged, type Query } from "@/lib/api";
import { can, type Permission, type Resource } from "@/lib/permissions";

export type CounterKey = "payment-requests" | "debtors" | "maintenances" | "custom-transports";

export type Counter = {
  key: CounterKey;
  label: string;
  description: string;
  href: string;
  count: number;
};

type CounterDefinition = Omit<Counter, "count"> & { resource: Resource; path: string; query?: Query };

// Only totalCount is needed, so each list is requested with pageSize=1.
const DEFINITIONS: CounterDefinition[] = [
  {
    key: "payment-requests",
    label: "Solicitudes por validar",
    description: "Comprobantes recibidos",
    href: "/payment-requests?isValidated=false",
    resource: "PAYMENT_REQUEST",
    path: "/payment-requests",
    query: { isValidated: false },
  },
  {
    key: "debtors",
    label: "Estudiantes con deuda",
    description: "Activos con saldo pendiente",
    href: "/debtors?isActive=true",
    resource: "DEBTOR",
    path: "/reports/debtors",
    query: { isActive: true },
  },
  {
    key: "maintenances",
    label: "Mantenimientos pendientes",
    description: "Programados y aún no realizados",
    href: "/maintenances",
    resource: "MAINTENANCE",
    path: "/maintenances/pending",
  },
  {
    key: "custom-transports",
    label: "Transportes pendientes",
    description: "Servicios especiales por realizar",
    href: "/custom-transports",
    resource: "CUSTOM_TRANSPORT",
    path: "/custom-transports/pending",
  },
];

async function count(definition: CounterDefinition): Promise<number | null> {
  try {
    const page = await apiGet<Paged<unknown>>(definition.path, { ...definition.query, page: 1, pageSize: 1 });
    return page.totalCount;
  } catch (error) {
    if (error instanceof ApiError) {
      return null;
    }
    throw error;
  }
}

/** Actionable counters for the home page, limited to what the user can read. Failed ones are skipped. */
export async function getPendingCounters(permissions: readonly Permission[]): Promise<Counter[]> {
  const visible = DEFINITIONS.filter((definition) => can(permissions, definition.resource, "READ"));
  const counts = await Promise.all(visible.map(count));
  return visible.flatMap((definition, index) => {
    const value = counts[index];
    if (value === null) {
      return [];
    }
    const { key, label, description, href } = definition;
    return [{ key, label, description, href, count: value }];
  });
}

export function hasCounterPermissions(permissions: readonly Permission[]): boolean {
  return DEFINITIONS.some((definition) => can(permissions, definition.resource, "READ"));
}
