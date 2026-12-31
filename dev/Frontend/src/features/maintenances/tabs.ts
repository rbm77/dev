import type { TabLink } from "@/components/shared/tab-links";

export const MAINTENANCE_TABS: readonly TabLink[] = [
  { value: "pending", label: "Pendientes", href: "/maintenances" },
  { value: "completed", label: "Completados", href: "/maintenances?status=completed" },
];
