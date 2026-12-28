import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateRangeText } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { StudentLink } from "@/components/shared/student-link";
import { SummaryCard } from "@/components/shared/summary-card";
import { getStudentName } from "@/features/catalogs/lookups";
import { deletePeriodicExemption } from "@/features/exemptions/actions";
import { getPeriodicExemption } from "@/features/exemptions/api";
import { PeriodicExemptionForm } from "@/features/exemptions/components/exemption-forms";
import { formatPercent } from "@/lib/format";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Exención periódica" };

export default async function PeriodicExemptionPage({ params }: PageProps<"/exemptions/periodic/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "PERIODIC_EXEMPTION", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const exemption = await getPeriodicExemption(id);
  if (!exemption) {
    notFound();
  }
  const studentName = await getStudentName(exemption.studentId);
  const canWrite = can(session.permissions, "PERIODIC_EXEMPTION", "WRITE");

  return (
    <>
      <PageHeader
        title="Exención periódica"
        backHref="/exemptions/periodic"
        backLabel="Exenciones periódicas"
        actions={
          canWrite && (
            <DeleteButton action={deletePeriodicExemption.bind(null, id)} entityLabel="esta exención" redirectTo="/exemptions/periodic" />
          )
        }
      />
      <SummaryCard
        value={formatPercent(exemption.percentage)}
        subtitle={<StudentLink id={exemption.studentId} name={studentName} />}
        facts={[
          { label: "Vigencia", value: <DateRangeText start={exemption.startDate} end={exemption.endDate} /> },
          { label: "Motivo", value: exemption.description || "No indica" },
        ]}
      />
      <PeriodicExemptionForm exemption={exemption} studentLabel={studentName} readOnly={!canWrite} />
    </>
  );
}
