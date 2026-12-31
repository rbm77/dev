import Home from "@/app/(app)/(home)/loading";
import CustomTransportsList from "@/app/(app)/custom-transports/(list)/loading";
import CustomTransportsNew from "@/app/(app)/custom-transports/new/loading";
import CustomTransportsId from "@/app/(app)/custom-transports/[id]/loading";
import Debtors from "@/app/(app)/debtors/loading";
import EmployeesList from "@/app/(app)/employees/(list)/loading";
import EmployeesNew from "@/app/(app)/employees/new/loading";
import EmployeesId from "@/app/(app)/employees/[id]/loading";
import ExemptionsPeriodicList from "@/app/(app)/exemptions/periodic/(list)/loading";
import ExemptionsPeriodicNew from "@/app/(app)/exemptions/periodic/new/loading";
import ExemptionsPeriodicId from "@/app/(app)/exemptions/periodic/[id]/loading";
import ExemptionsSpecificList from "@/app/(app)/exemptions/specific/(list)/loading";
import ExemptionsSpecificNew from "@/app/(app)/exemptions/specific/new/loading";
import ExemptionsSpecificId from "@/app/(app)/exemptions/specific/[id]/loading";
import ExpensesKindList from "@/app/(app)/expenses/[kind]/(list)/loading";
import ExpensesKindNew from "@/app/(app)/expenses/[kind]/new/loading";
import ExpensesKindId from "@/app/(app)/expenses/[kind]/[id]/loading";
import Grades from "@/app/(app)/grades/loading";
import IncidentsList from "@/app/(app)/incidents/(list)/loading";
import IncidentsNew from "@/app/(app)/incidents/new/loading";
import IncidentsId from "@/app/(app)/incidents/[id]/loading";
import MaintenancesList from "@/app/(app)/maintenances/(list)/loading";
import MaintenancesNew from "@/app/(app)/maintenances/new/loading";
import MaintenancesId from "@/app/(app)/maintenances/[id]/loading";
import PaymentPeriodsList from "@/app/(app)/payment-periods/(list)/loading";
import PaymentPeriodsNew from "@/app/(app)/payment-periods/new/loading";
import PaymentPeriodsId from "@/app/(app)/payment-periods/[id]/loading";
import PaymentRequests from "@/app/(app)/payment-requests/loading";
import PaymentsList from "@/app/(app)/payments/(list)/loading";
import PaymentsNew from "@/app/(app)/payments/new/loading";
import PaymentsId from "@/app/(app)/payments/[id]/loading";
import Profile from "@/app/(app)/profile/loading";
import Routes from "@/app/(app)/routes/loading";
import SettingsCompany from "@/app/(app)/settings/company/loading";
import SettingsCriticalUsers from "@/app/(app)/settings/critical-users/loading";
import SettingsIntegrations from "@/app/(app)/settings/integrations/loading";
import SettingsRolesList from "@/app/(app)/settings/roles/(list)/loading";
import SettingsRolesId from "@/app/(app)/settings/roles/[id]/loading";
import SettingsUsersList from "@/app/(app)/settings/users/(list)/loading";
import SettingsUsersNew from "@/app/(app)/settings/users/new/loading";
import SettingsUsersId from "@/app/(app)/settings/users/[id]/loading";
import StudentsList from "@/app/(app)/students/(list)/loading";
import StudentsNew from "@/app/(app)/students/new/loading";
import StudentsQr from "@/app/(app)/students/qr/loading";
import StudentsId from "@/app/(app)/students/[id]/loading";
import VacationsList from "@/app/(app)/vacations/(list)/loading";
import VacationsNew from "@/app/(app)/vacations/new/loading";
import VacationsId from "@/app/(app)/vacations/[id]/loading";
import VehiclesList from "@/app/(app)/vehicles/(list)/loading";
import VehiclesNew from "@/app/(app)/vehicles/new/loading";
import VehiclesId from "@/app/(app)/vehicles/[id]/loading";

/*
 * Silhouette of each page: the same loading.tsx that Next shows, at hand in the browser so it can
 * be shown on the tap, without waiting for the server. A new page goes here too.
 * Fixed addresses go before the ones with a param that could also match.
 */
const SILHOUETTES: readonly (readonly [route: string, silhouette: React.ComponentType])[] = [
  ["/", Home],
  ["/custom-transports", CustomTransportsList],
  ["/custom-transports/new", CustomTransportsNew],
  ["/custom-transports/[id]", CustomTransportsId],
  ["/debtors", Debtors],
  ["/employees", EmployeesList],
  ["/employees/new", EmployeesNew],
  ["/employees/[id]", EmployeesId],
  ["/exemptions/periodic", ExemptionsPeriodicList],
  ["/exemptions/periodic/new", ExemptionsPeriodicNew],
  ["/exemptions/periodic/[id]", ExemptionsPeriodicId],
  ["/exemptions/specific", ExemptionsSpecificList],
  ["/exemptions/specific/new", ExemptionsSpecificNew],
  ["/exemptions/specific/[id]", ExemptionsSpecificId],
  // Opens the first category.
  ["/expenses", ExpensesKindList],
  ["/expenses/[kind]", ExpensesKindList],
  ["/expenses/[kind]/new", ExpensesKindNew],
  ["/expenses/[kind]/[id]", ExpensesKindId],
  ["/grades", Grades],
  ["/incidents", IncidentsList],
  ["/incidents/new", IncidentsNew],
  ["/incidents/[id]", IncidentsId],
  ["/maintenances", MaintenancesList],
  ["/maintenances/new", MaintenancesNew],
  ["/maintenances/[id]", MaintenancesId],
  ["/payment-periods", PaymentPeriodsList],
  ["/payment-periods/new", PaymentPeriodsNew],
  ["/payment-periods/[id]", PaymentPeriodsId],
  ["/payment-requests", PaymentRequests],
  ["/payments", PaymentsList],
  ["/payments/new", PaymentsNew],
  ["/payments/[id]", PaymentsId],
  ["/profile", Profile],
  ["/routes", Routes],
  ["/settings/company", SettingsCompany],
  ["/settings/critical-users", SettingsCriticalUsers],
  ["/settings/integrations", SettingsIntegrations],
  ["/settings/roles", SettingsRolesList],
  ["/settings/roles/[id]", SettingsRolesId],
  ["/settings/users", SettingsUsersList],
  ["/settings/users/new", SettingsUsersNew],
  ["/settings/users/[id]", SettingsUsersId],
  ["/students", StudentsList],
  ["/students/new", StudentsNew],
  ["/students/qr", StudentsQr],
  ["/students/[id]", StudentsId],
  ["/vacations", VacationsList],
  ["/vacations/new", VacationsNew],
  ["/vacations/[id]", VacationsId],
  ["/vehicles", VehiclesList],
  ["/vehicles/new", VehiclesNew],
  ["/vehicles/[id]", VehiclesId],
];

/** Silhouette of an address, or null when it has none. */
export function findSilhouette(pathname: string): React.ComponentType | null {
  const path = pathname.split("/");
  const found = SILHOUETTES.find(([route]) => {
    const parts = route.split("/");
    return parts.length === path.length && parts.every((part, index) => part.startsWith("[") || part === path[index]);
  });
  return found?.[1] ?? null;
}
