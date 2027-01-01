import type { Metadata } from "next";
import { notFound } from "next/navigation";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateText } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { ReceiptColon } from "@/components/shared/receipt-icon";
import { ActiveBadge } from "@/components/shared/status-badge";
import { CardSkeleton, FormSkeleton, Skeleton } from "@/components/shared/skeletons";
import { TabLinks, type TabLink } from "@/components/shared/tab-links";
import { TabPanel } from "@/components/shared/tab-panel";
import { deleteEmployee } from "@/features/employees/actions";
import { getEmployee, listSalaries } from "@/features/employees/api";
import { EmployeeForm } from "@/features/employees/components/employee-form";
import { SalariesPanel } from "@/features/employees/components/salaries-panel";
import { positionOf } from "@/features/employees/position";
import { fullName } from "@/lib/format";
import { can } from "@/lib/permissions";
import { getOptionParam } from "@/lib/search-params";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Empleado" };

export default async function EmployeePage({ params, searchParams }: PageProps<"/employees/[id]">) {
  const session = await verifySession();
  const permissions = session.permissions;
  if (!can(permissions, "EMPLOYEE", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const canReadSalaries = can(permissions, "SALARY", "READ");
  const tab = canReadSalaries ? (getOptionParam(await searchParams, "tab", ["salaries"] as const) ?? "data") : "data";

  const employee = await getEmployee(id);
  if (!employee) {
    notFound();
  }
  const name = fullName(employee.name, employee.lastName);
  const facts = [
    { label: "Puesto", value: positionOf(employee) },
    { label: "Estado", value: <ActiveBadge active={employee.isActive} /> },
    { label: "Fecha de ingreso", value: <DateText value={employee.hireDate} /> },
    ...(employee.driverDetails?.licenseNumber
      ? [{ label: "Licencia vence", value: <DateText value={employee.driverDetails.licenseExpiryDate} /> }]
      : []),
  ];
  const tabs: TabLink[] = [{ value: "data", label: "Datos", href: `/employees/${id}` }];
  if (canReadSalaries) {
    tabs.push({ value: "salaries", label: "Salarios", href: `/employees/${id}?tab=salaries` });
  }

  return (
    <>
      <PageHeader
        title={name}
        backHref="/employees"
        backLabel="Empleados"
        actions={
          can(permissions, "EMPLOYEE", "WRITE") && (
            <DeleteButton action={deleteEmployee.bind(null, id)} entityLabel={`a ${name}`} redirectTo="/employees" />
          )
        }
      />
      <Card className="mb-5">
        <CardContent className="gap-4 lg:flex-row lg:items-center lg:justify-between">
          <dl className="grid grid-cols-2 gap-x-6 gap-y-3 md:flex md:flex-wrap md:gap-x-10">
            {facts.map((fact) => (
              <div key={fact.label} className="min-w-0">
                <dt className="text-sm text-muted-foreground">{fact.label}</dt>
                <dd className="font-medium break-words">{fact.value}</dd>
              </div>
            ))}
          </dl>
          {can(permissions, "EXPENSE", "WRITE") && (
            <div className="flex border-t pt-4 max-sm:*:flex-1 lg:shrink-0 lg:border-0 lg:pt-0">
              <Button asChild variant="outline">
                <Link href={`/expenses/salary/new?employeeId=${id}`}>
                  <ReceiptColon aria-hidden />
                  Registrar pago de salario
                </Link>
              </Button>
            </div>
          )}
        </CardContent>
      </Card>
      {tabs.length > 1 && <TabLinks tabs={tabs} active={tab} label="Secciones del empleado" />}
      <TabPanel skeletons={{
          "": <FormSkeleton sections={[6, { fields: ["half", "switch"] }, { fields: ["switch"] }]} />,
          salaries: (
            <Skeleton>
              <CardSkeleton />
            </Skeleton>
          ),
        }}>
        {tab === "salaries" ? (
          <SalariesPanel employeeId={id} salaries={await listSalaries(id)} canWrite={can(permissions, "SALARY", "WRITE")} />
        ) : (
          <EmployeeForm employee={employee} readOnly={!can(permissions, "EMPLOYEE", "WRITE")} />
        )}
      </TabPanel>
    </>
  );
}
