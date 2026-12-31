import {
  Banknote,
  CalendarCog,
  CalendarPlus,
  CarFront,
  CircleCheckBig,
  FilePlus,
  Plus,
  SquarePen,
  UserPlus,
  type LucideIcon,
} from "lucide-react";
import { visibleNavGroups } from "@/lib/navigation";
import { can, type Permission, type Resource } from "@/lib/permissions";

export type Shortcut = { href: string; label: string; icon: LucideIcon; /** Filled with terracotta: the first one. */ main: boolean };

type Action = {
  resource: Resource;
  href: string;
  label: string;
  icon: LucideIcon;
  /** Permission to open the page, when it is not the one of the action. */
  page?: Resource;
};

/**
 * What a user can do, from the most to the least frequent in daily work: the first one that the
 * permissions allow is the main action of the home page. The names are the ones of each page.
 */
const ACTIONS: readonly Action[] = [
  { resource: "PAYMENT", href: "/payments/new", label: "Registrar pago", icon: Banknote },
  { resource: "PAYMENT_APPROVAL", page: "PAYMENT_REQUEST", href: "/payment-requests", label: "Aprobar pagos", icon: CircleCheckBig },
  { resource: "EXPENSE", href: "/expenses/general/new", label: "Registrar gasto", icon: FilePlus },
  { resource: "MAINTENANCE", href: "/maintenances/new", label: "Programar mantenimiento", icon: CalendarPlus },
  { resource: "CUSTOM_TRANSPORT", href: "/custom-transports/new", label: "Programar transporte", icon: CalendarPlus },
  { resource: "INCIDENT", href: "/incidents/new", label: "Registrar incidente", icon: FilePlus },
  { resource: "STUDENT", href: "/students/new", label: "Nuevo estudiante", icon: UserPlus },
  { resource: "VEHICLE", href: "/vehicles/new", label: "Nuevo vehículo", icon: Plus },
  { resource: "EMPLOYEE", href: "/employees/new", label: "Nuevo empleado", icon: UserPlus },
  { resource: "SPECIFIC_EXEMPTION", href: "/exemptions/specific/new", label: "Nueva exención", icon: Plus },
  { resource: "PERIODIC_EXEMPTION", href: "/exemptions/periodic/new", label: "Nueva exención", icon: Plus },
  { resource: "VACATION", href: "/vacations/new", label: "Registrar vacaciones", icon: CalendarPlus },
  { resource: "PAYMENT_PERIOD", href: "/payment-periods/new", label: "Configurar cobro", icon: CalendarCog },
  { resource: "USER", href: "/settings/users/new", label: "Nuevo usuario", icon: UserPlus },
  // These are created and edited in windows of their own page.
  { resource: "ROUTE", href: "/routes", label: "Editar rutas", icon: SquarePen },
  { resource: "GRADE", href: "/grades", label: "Editar grados", icon: SquarePen },
  { resource: "ROLE", href: "/settings/roles", label: "Editar roles", icon: SquarePen },
  { resource: "COMPANY", href: "/settings/company", label: "Editar empresa", icon: SquarePen },
  { resource: "EMAIL_ACCOUNT", href: "/settings/integrations", label: "Editar integraciones", icon: SquarePen },
  { resource: "EMAIL_SENDER", href: "/settings/integrations", label: "Editar integraciones", icon: SquarePen },
  { resource: "WHATSAPP_ACCOUNT", href: "/settings/integrations", label: "Editar integraciones", icon: SquarePen },
  { resource: "SMS_DEVICE", href: "/settings/integrations", label: "Editar integraciones", icon: SquarePen },
];

/** Shorter names, so they fit below the circle. */
const SHORT_LABELS: Readonly<Record<string, string>> = {
  Administración: "Administrar",
  "Transportes especiales": "Transportes",
};

/** Word that does not fit below a circle on phones in the usual size, like "Mantenimientos". */
const LONG_WORD = /\S{13,}/;

export function hasLongNames(shortcuts: readonly Shortcut[]): boolean {
  return shortcuts.some(({ label }) => LONG_WORD.test(label));
}

/**
 * Main action of the user and its sections: one per group of the menu or, when there is a single
 * group, one per section. The first one is always filled, also for a user who can only read.
 */
export function getShortcuts(permissions: readonly Permission[]): Shortcut[] {
  const action = ACTIONS.find(
    ({ resource, page }) => can(permissions, resource, "WRITE") && (!page || can(permissions, page, "READ")),
  );
  const groups = visibleNavGroups(permissions);
  const sections =
    groups.length === 1
      ? groups[0].items.filter((item) => item.href !== action?.href)
      : groups.map(({ id, label, icon, items }) => ({
          href: items[0].href,
          label,
          // The bus of the page is the one in the landscape.
          icon: id === "fleet" ? CarFront : icon,
        }));

  return [...(action ? [action] : []), ...sections].map(({ href, label, icon }, index) => ({
    href,
    label: SHORT_LABELS[label] ?? label,
    icon,
    main: index === 0,
  }));
}
