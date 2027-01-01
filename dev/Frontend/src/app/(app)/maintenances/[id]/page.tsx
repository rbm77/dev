import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { CompleteButton } from "@/components/shared/complete-button";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateText } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { ReceiptColon } from "@/components/shared/receipt-icon";
import { RecordLink } from "@/components/shared/record-link";
import { StatusBadge } from "@/components/shared/status-badge";
import { SummaryCard } from "@/components/shared/summary-card";
import { getAssignableVehicleOptions, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { completeMaintenance, deleteMaintenance } from "@/features/maintenances/actions";
import { getMaintenance } from "@/features/maintenances/api";
import { MaintenanceForm } from "@/features/maintenances/components/maintenance-form";
import { maintenanceTypeLabel } from "@/lib/enums";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Mantenimiento" };

export default async function MaintenancePage({ params }: PageProps<"/maintenances/[id]">) {
  const session = await verifySession();
  const permissions = session.permissions;
  if (!can(permissions, "MAINTENANCE", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const maintenance = await getMaintenance(id);
  if (!maintenance) {
    notFound();
  }
  const vehicleOptions = await getAssignableVehicleOptions(maintenance.vehicleId);
  const canWrite = can(permissions, "MAINTENANCE", "WRITE");
  const completed = Boolean(maintenance.completedDate);

  return (
    <>
      <PageHeader
        title="Mantenimiento"
        backHref={completed ? "/maintenances?status=completed" : "/maintenances"}
        backLabel="Mantenimientos"
        actions={
          <>
            {canWrite && !completed && (
              <CompleteButton
                action={completeMaintenance.bind(null, id)}
                title="Completar mantenimiento"
                description="Indica la fecha en que se realizó el mantenimiento."
              />
            )}
            {can(permissions, "EXPENSE", "WRITE") && (
              <Button asChild variant="outline">
                <Link href={`/expenses/maintenance/new?maintenanceId=${id}`}>
                  <ReceiptColon aria-hidden />
                  Registrar gasto
                </Link>
              </Button>
            )}
            {canWrite && (
              <DeleteButton action={deleteMaintenance.bind(null, id)} entityLabel="este mantenimiento" redirectTo="/maintenances" />
            )}
          </>
        }
      />
      <SummaryCard
        value={maintenanceTypeLabel(maintenance.type)}
        subtitle={
          <RecordLink resource="VEHICLE" href={`/vehicles/${maintenance.vehicleId}`}>
            {labelOf(toLabelMap(vehicleOptions), maintenance.vehicleId)}
          </RecordLink>
        }
        facts={[
          {
            label: "Estado",
            value: <StatusBadge tone={completed ? "success" : "warning"}>{completed ? "Completado" : "Pendiente"}</StatusBadge>,
          },
          { label: "Programado", value: <DateText value={maintenance.scheduledDate} /> },
          ...(completed ? [{ label: "Realizado", value: <DateText value={maintenance.completedDate} /> }] : []),
        ]}
      />
      <MaintenanceForm maintenance={maintenance} vehicleOptions={vehicleOptions} readOnly={!canWrite} />
    </>
  );
}
