import { can, type Permission, type Resource } from "@/lib/permissions";

/*
 * What each user sees in the home page. The page and its silhouette use the same rules, so the
 * silhouette has the same blocks in the same place.
 */

export type PendingKey = "payment-requests" | "debtors" | "maintenances" | "custom-transports";

const PENDING: readonly (readonly [PendingKey, Resource])[] = [
  ["payment-requests", "PAYMENT_REQUEST"],
  ["debtors", "DEBTOR"],
  ["maintenances", "MAINTENANCE"],
  ["custom-transports", "CUSTOM_TRANSPORT"],
];

/** Pending cards that the user can see, in order. */
export function visiblePending(permissions: readonly Permission[]): PendingKey[] {
  return PENDING.filter(([, resource]) => can(permissions, resource, "READ")).map(([key]) => key);
}

export function canSeeIncome(permissions: readonly Permission[]): boolean {
  return can(permissions, "PAYMENT", "READ");
}

export function canSeeAgenda(permissions: readonly Permission[]): boolean {
  return can(permissions, "MAINTENANCE", "READ") || can(permissions, "CUSTOM_TRANSPORT", "READ");
}
