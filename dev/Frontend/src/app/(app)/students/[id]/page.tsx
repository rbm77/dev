import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Banknote, Percent } from "lucide-react";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { DeleteButton } from "@/components/shared/delete-button";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { ActiveBadge } from "@/components/shared/status-badge";
import { FormSkeleton, ListContentSkeleton } from "@/components/shared/skeletons";
import { TabLinks, type TabLink } from "@/components/shared/tab-links";
import { TabPanel } from "@/components/shared/tab-panel";
import { getAssignableRouteOptions, getGradeOptions, getRouteOptions, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { deleteStudent } from "@/features/students/actions";
import { getStudent, listContacts } from "@/features/students/api";
import { ContactsPanel } from "@/features/students/components/contacts-panel";
import { StudentForm } from "@/features/students/components/student-form";
import { fullName } from "@/lib/format";
import { can } from "@/lib/permissions";
import { getOptionParam } from "@/lib/search-params";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Estudiante" };

export default async function StudentPage({ params, searchParams }: PageProps<"/students/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "STUDENT", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }

  const permissions = session.permissions;
  const canReadContacts = can(permissions, "CONTACT", "READ");
  const tab = canReadContacts ? (getOptionParam(await searchParams, "tab", ["contacts"] as const) ?? "data") : "data";

  const [student, routeOptions, gradeOptions] = await Promise.all([getStudent(id), getRouteOptions(), getGradeOptions()]);
  if (!student) {
    notFound();
  }
  const name = fullName(student.name, student.lastName);
  const canReadPayments = can(permissions, "PAYMENT", "READ");
  const canReadExemptions = can(permissions, "PERIODIC_EXEMPTION", "READ");

  const tabs: TabLink[] = [{ value: "data", label: "Datos", href: `/students/${id}` }];
  if (canReadContacts) {
    tabs.push({ value: "contacts", label: "Contactos", href: `/students/${id}?tab=contacts` });
  }

  return (
    <>
      <PageHeader
        title={name}
        backHref="/students"
        backLabel="Estudiantes"
        actions={
          can(permissions, "STUDENT", "WRITE") && (
            <DeleteButton action={deleteStudent.bind(null, id)} entityLabel={`a ${name}`} redirectTo="/students" />
          )
        }
      />
      <Card className="mb-5">
        <CardContent className="gap-4 md:flex-row md:items-center md:justify-between">
          <dl className="flex justify-between gap-x-4 md:justify-start md:gap-x-10">
            <div className="min-w-0">
              <dt className="text-sm text-muted-foreground">Ruta</dt>
              <dd className="font-medium break-words">{labelOf(toLabelMap(routeOptions), student.routeId)}</dd>
            </div>
            <div className="min-w-0">
              <dt className="text-sm text-muted-foreground">Grado</dt>
              <dd className="font-medium break-words">{labelOf(toLabelMap(gradeOptions), student.gradeId)}</dd>
            </div>
            <div className="shrink-0">
              <dt className="text-sm text-muted-foreground">Estado</dt>
              <dd className="flex h-6 items-center">
                <ActiveBadge active={student.isActive} />
              </dd>
            </div>
          </dl>
          {(canReadPayments || canReadExemptions) && (
            <div className="flex gap-2 border-t pt-4 *:flex-1 md:shrink-0 md:border-0 md:pt-0 md:*:flex-none">
              {canReadPayments && (
                <Button asChild variant="outline">
                  <Link href={`/payments?studentId=${id}`}>
                    <Banknote aria-hidden />
                    Pagos
                  </Link>
                </Button>
              )}
              {canReadExemptions && (
                <Button asChild variant="outline">
                  <Link href={`/exemptions/periodic?studentId=${id}`}>
                    <Percent aria-hidden />
                    Exenciones
                  </Link>
                </Button>
              )}
            </div>
          )}
        </CardContent>
      </Card>
      {tabs.length > 1 && <TabLinks tabs={tabs} active={tab} label="Secciones del estudiante" />}
      <TabPanel skeletons={{ "": <FormSkeleton sections={[4, { fields: ["half", "half", "switch"] }]} />, contacts: <ListContentSkeleton rows={2} /> }}>
        {tab === "contacts" ? (
          <ContactsPanel studentId={id} contacts={await listContacts(id)} canWrite={can(permissions, "CONTACT", "WRITE")} />
        ) : (
          <StudentForm
            student={student}
            routeOptions={await getAssignableRouteOptions(student.routeId)}
            gradeOptions={gradeOptions}
            readOnly={!can(permissions, "STUDENT", "WRITE")}
          />
        )}
      </TabPanel>
    </>
  );
}
