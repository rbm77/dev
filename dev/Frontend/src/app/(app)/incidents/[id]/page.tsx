import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateText } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { ReceiptColon } from "@/components/shared/receipt-icon";
import { RecordLink } from "@/components/shared/record-link";
import { SummaryCard } from "@/components/shared/summary-card";
import { getAssignableDriverOptions, getAssignableVehicleOptions, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { deleteIncident } from "@/features/incidents/actions";
import { getIncident } from "@/features/incidents/api";
import { IncidentForm } from "@/features/incidents/components/incident-form";
import { incidentTypeLabel } from "@/lib/enums";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Incidente" };

export default async function IncidentPage({ params }: PageProps<"/incidents/[id]">) {
  const session = await verifySession();
  const permissions = session.permissions;
  if (!can(permissions, "INCIDENT", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const incident = await getIncident(id);
  if (!incident) {
    notFound();
  }
  const [vehicleOptions, driverOptions] = await Promise.all([
    getAssignableVehicleOptions(incident.vehicleId),
    getAssignableDriverOptions(incident.driverId),
  ]);
  const canWrite = can(permissions, "INCIDENT", "WRITE");

  return (
    <>
      <PageHeader
        title="Incidente"
        backHref="/incidents"
        backLabel="Incidentes"
        actions={
          <>
            {can(permissions, "EXPENSE", "WRITE") && (
              <Button asChild variant="outline">
                <Link href={`/expenses/incident/new?incidentId=${id}`}>
                  <ReceiptColon aria-hidden />
                  Registrar gasto
                </Link>
              </Button>
            )}
            {canWrite && <DeleteButton action={deleteIncident.bind(null, id)} entityLabel="este incidente" redirectTo="/incidents" />}
          </>
        }
      />
      <SummaryCard
        value={incidentTypeLabel(incident.type)}
        subtitle={
          incident.vehicleId ? (
            <RecordLink resource="VEHICLE" href={`/vehicles/${incident.vehicleId}`}>
              {labelOf(toLabelMap(vehicleOptions), incident.vehicleId)}
            </RecordLink>
          ) : (
            "Sin vehículo"
          )
        }
        facts={[
          { label: "Fecha", value: <DateText value={incident.date} /> },
          {
            label: "Conductor",
            value: incident.driverId ? labelOf(toLabelMap(driverOptions), incident.driverId) : "Sin conductor",
          },
        ]}
      />
      <IncidentForm incident={incident} vehicleOptions={vehicleOptions} driverOptions={driverOptions} readOnly={!canWrite} />
    </>
  );
}
