import "server-only";

import {
  getAssignableDriverOptions,
  getAssignableEmployeeOptions,
  getAssignableVehicleOptions,
  getDriverOptions,
  getEmployeeOptions,
  getIncidentOptions,
  getMaintenanceOptions,
  getVehicleOptions,
} from "@/features/catalogs/lookups";
import type { ExpenseOptions } from "./components/expense-form";
import type { ExpenseKind } from "./kinds";
import type { Expense } from "./types";

/** Select options needed by the filters of each expense kind. */
export async function getExpenseOptions(kind: ExpenseKind): Promise<ExpenseOptions> {
  switch (kind) {
    case "fuel": {
      const [vehicles, drivers] = await Promise.all([getVehicleOptions(), getDriverOptions()]);
      return { vehicles, drivers };
    }
    case "maintenance":
      return { maintenances: await getMaintenanceOptions() };
    case "salary":
      return { employees: await getEmployeeOptions() };
    case "incident":
      return { incidents: await getIncidentOptions() };
    default:
      return {};
  }
}

/** Same options for the form, which only offers active vehicles, drivers and employees plus the expense's current ones. */
export async function getExpenseFormOptions(kind: ExpenseKind, expense?: Expense): Promise<ExpenseOptions> {
  switch (kind) {
    case "fuel": {
      const [vehicles, drivers] = await Promise.all([
        getAssignableVehicleOptions(expense?.vehicleId),
        getAssignableDriverOptions(expense?.driverId),
      ]);
      return { vehicles, drivers };
    }
    case "salary":
      return { employees: await getAssignableEmployeeOptions(expense?.employeeId) };
    default:
      return getExpenseOptions(kind);
  }
}
