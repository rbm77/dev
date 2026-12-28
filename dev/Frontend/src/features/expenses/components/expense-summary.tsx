import { DateText, Money } from "@/components/shared/formatted";
import { RecordLink } from "@/components/shared/record-link";
import { SummaryCard } from "@/components/shared/summary-card";
import type { Option } from "@/components/forms/fields";
import { labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { formatNumber } from "@/lib/format";
import type { Resource } from "@/lib/permissions";
import type { ExpenseKind } from "../kinds";
import type { Expense } from "../types";
import type { ExpenseOptions } from "./expense-form";

type ExpenseSummaryProps = { kind: ExpenseKind; expense: Expense; options: ExpenseOptions };

/** Amount of the expense, what it was for and its date. */
export function ExpenseSummary({ kind, expense, options }: ExpenseSummaryProps) {
  const reference = (resource: Resource, path: string, id: number | undefined, labels: Option[] = []) =>
    id ? (
      <RecordLink resource={resource} href={`${path}/${id}`}>
        {labelOf(toLabelMap(labels), id)}
      </RecordLink>
    ) : (
      "—"
    );
  const subtitles: Record<ExpenseKind, () => React.ReactNode> = {
    general: () => expense.description || "Sin descripción",
    fuel: () => reference("VEHICLE", "/vehicles", expense.vehicleId, options.vehicles),
    maintenance: () => reference("MAINTENANCE", "/maintenances", expense.maintenanceId, options.maintenances),
    salary: () => reference("EMPLOYEE", "/employees", expense.employeeId, options.employees),
    incident: () => reference("INCIDENT", "/incidents", expense.incidentId, options.incidents),
  };

  return (
    <SummaryCard
      value={<Money value={expense.amount} />}
      subtitle={subtitles[kind]()}
      facts={[
        { label: "Fecha", value: <DateText value={expense.date} /> },
        ...(kind === "fuel"
          ? [
              { label: "Litros", value: formatNumber(expense.liters ?? 0) },
              { label: "Conductor", value: reference("EMPLOYEE", "/employees", expense.driverId, options.drivers) },
            ]
          : []),
      ]}
    />
  );
}
