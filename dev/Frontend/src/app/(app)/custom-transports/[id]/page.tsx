import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { CompleteButton } from "@/components/shared/complete-button";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateText, Money } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { RecordLink } from "@/components/shared/record-link";
import { StatusBadge } from "@/components/shared/status-badge";
import { SummaryCard } from "@/components/shared/summary-card";
import { getAssignableDriverOptions, getAssignableVehicleOptions, getVehiclePlates, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { completeCustomTransport, deleteCustomTransport } from "@/features/custom-transports/actions";
import { getCustomTransport } from "@/features/custom-transports/api";
import { CustomTransportForm } from "@/features/custom-transports/components/custom-transport-form";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Transporte especial" };

export default async function CustomTransportPage({ params }: PageProps<"/custom-transports/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "CUSTOM_TRANSPORT", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const transport = await getCustomTransport(id);
  if (!transport) {
    notFound();
  }
  const [vehicleOptions, driverOptions, plates] = await Promise.all([
    getAssignableVehicleOptions(transport.vehicleId),
    getAssignableDriverOptions(transport.driverId),
    getVehiclePlates(),
  ]);
  const canWrite = can(session.permissions, "CUSTOM_TRANSPORT", "WRITE");
  const completed = Boolean(transport.completedDate);

  return (
    <>
      <PageHeader
        title="Transporte especial"
        backHref={completed ? "/custom-transports?status=completed" : "/custom-transports"}
        backLabel="Transportes especiales"
        actions={
          <>
            {canWrite && !completed && (
              <CompleteButton
                action={completeCustomTransport.bind(null, id)}
                title="Completar transporte"
                description="Indica la fecha en que se realizó el servicio."
              />
            )}
            {canWrite && (
              <DeleteButton action={deleteCustomTransport.bind(null, id)} entityLabel="este transporte" redirectTo="/custom-transports" />
            )}
          </>
        }
      />
      <SummaryCard
        value={<Money value={transport.amount} />}
        subtitle={transport.description || "Sin descripción"}
        facts={[
          {
            label: "Estado",
            value: <StatusBadge tone={completed ? "success" : "warning"}>{completed ? "Completado" : "Pendiente"}</StatusBadge>,
          },
          { label: "Programado", value: <DateText value={transport.scheduledDate} /> },
          ...(completed ? [{ label: "Realizado", value: <DateText value={transport.completedDate} /> }] : []),
          {
            label: "Vehículo",
            value: (
              <RecordLink resource="VEHICLE" href={`/vehicles/${transport.vehicleId}`}>
                {labelOf(plates, transport.vehicleId)}
              </RecordLink>
            ),
          },
          { label: "Conductor", value: labelOf(toLabelMap(driverOptions), transport.driverId) },
        ]}
      />
      <CustomTransportForm
        transport={transport}
        vehicleOptions={vehicleOptions}
        driverOptions={driverOptions}
        readOnly={!canWrite}
      />
    </>
  );
}
