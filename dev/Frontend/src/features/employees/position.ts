import type { Employee, EmployeeListItem } from "@/features/catalogs/types";

/** Drivers are the employees that have a license. */
export function positionOf({ driverDetails }: Pick<Employee | EmployeeListItem, "driverDetails">): string {
  return driverDetails?.licenseNumber ? "Conductor" : "Empleado";
}
