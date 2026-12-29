import type { RolePermission } from "@/features/catalogs/types";
import { NAV_GROUPS, type NavGroup } from "@/lib/navigation";
import { RESOURCES, type Resource } from "@/lib/permissions";

/** Resources of each menu group, in the order of the menu. */
const AREA_RESOURCES: Readonly<Record<NavGroup["id"], readonly Resource[]>> = {
  billing: [
    "PAYMENT_REQUEST",
    "PAYMENT_APPROVAL",
    "PAYMENT",
    "DEBTOR",
    "PAYMENT_PERIOD",
    "SPECIFIC_EXEMPTION",
    "PERIODIC_EXEMPTION",
    "VACATION",
  ],
  students: ["STUDENT", "CONTACT", "ROUTE", "GRADE"],
  fleet: ["VEHICLE", "MAINTENANCE", "INCIDENT", "CUSTOM_TRANSPORT"],
  staff: ["EMPLOYEE", "SALARY"],
  expenses: ["EXPENSE"],
  admin: ["COMPANY", "USER", "ROLE", "EMAIL_ACCOUNT", "EMAIL_SENDER", "WHATSAPP_ACCOUNT", "SMS_DEVICE", "OWN_USER"],
};

export type PermissionArea = { id: string; label: string; permissions: RolePermission[] };

export function toResource(description: string | undefined): Resource | null {
  return RESOURCES.find((resource) => resource === description) ?? null;
}

/** Groups the permissions like the menu. Resources this version does not know go last, so none is hidden. */
export function groupByArea(permissions: readonly RolePermission[]): PermissionArea[] {
  const placed = new Set<RolePermission>();
  const areas: PermissionArea[] = NAV_GROUPS.map((group) => {
    const items = AREA_RESOURCES[group.id].flatMap((resource) =>
      permissions.filter((permission) => permission.description === resource),
    );
    items.forEach((item) => placed.add(item));
    return { id: group.id, label: group.label, permissions: items };
  });
  areas.push({ id: "other", label: "Otros", permissions: permissions.filter((permission) => !placed.has(permission)) });
  return areas.filter((area) => area.permissions.length > 0);
}
