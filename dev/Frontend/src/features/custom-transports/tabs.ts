import type { TabLink } from "@/components/shared/tab-links";

export const CUSTOM_TRANSPORT_TABS: readonly TabLink[] = [
  { value: "pending", label: "Pendientes", href: "/custom-transports" },
  { value: "completed", label: "Completados", href: "/custom-transports?status=completed" },
];
