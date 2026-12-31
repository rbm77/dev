import type { TabLink } from "@/components/shared/tab-links";

// The five expense endpoints share date/amount/description; each subtype adds
// its own reference (Features/Expenses, FuelExpenses, MaintenanceExpenses,
// SalaryExpenses, IncidentExpenses). All require the EXPENSE permission.

export const EXPENSE_KINDS = ["general", "fuel", "maintenance", "salary", "incident"] as const;
export type ExpenseKind = (typeof EXPENSE_KINDS)[number];

type KindInfo = {
  /** Tab label. */
  label: string;
  /** Noun used in titles and messages. */
  noun: string;
  /** Noun of the empty list. */
  plural: string;
  /** API base path. */
  endpoint: string;
};

export const EXPENSE_KIND_INFO: Readonly<Record<ExpenseKind, KindInfo>> = {
  general: { label: "Generales", noun: "gasto general", plural: "gastos generales", endpoint: "/expenses" },
  fuel: { label: "Combustible", noun: "gasto de combustible", plural: "gastos de combustible", endpoint: "/fuel-expenses" },
  maintenance: { label: "Mantenimiento", noun: "gasto de mantenimiento", plural: "gastos de mantenimiento", endpoint: "/maintenance-expenses" },
  salary: { label: "Salarios", noun: "pago de salario", plural: "pagos de salario", endpoint: "/salary-expenses" },
  incident: { label: "Incidentes", noun: "gasto por incidente", plural: "gastos por incidentes", endpoint: "/incident-expenses" },
};

export const EXPENSE_TABS: readonly TabLink[] = EXPENSE_KINDS.map((kind) => ({
  value: kind,
  label: EXPENSE_KIND_INFO[kind].label,
  href: `/expenses/${kind}`,
}));

export function toExpenseKind(value: string): ExpenseKind | null {
  return EXPENSE_KINDS.find((kind) => kind === value) ?? null;
}
