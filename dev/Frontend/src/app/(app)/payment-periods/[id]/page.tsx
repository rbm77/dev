import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { CalendarClock } from "lucide-react";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { DeleteButton } from "@/components/shared/delete-button";
import { EmptyState } from "@/components/shared/empty-state";
import { DateText, Money } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { Pagination } from "@/components/shared/pagination";
import { SummaryCard } from "@/components/shared/summary-card";
import { deletePaymentPeriodRequest } from "@/features/payment-periods/actions";
import { getPaymentPeriodRequest, listPaymentPeriods } from "@/features/payment-periods/api";
import { PaymentPeriodRequestForm } from "@/features/payment-periods/components/payment-period-request-form";
import { formatWeekday } from "@/lib/dates";
import { formatFrequency } from "@/lib/format";
import { can } from "@/lib/permissions";
import { getPage } from "@/lib/search-params";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Configuración de cobro" };

const PERIODS_PAGE_SIZE = 24;

export default async function PaymentPeriodRequestPage({ params, searchParams }: PageProps<"/payment-periods/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "PAYMENT_PERIOD", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const query = await searchParams;
  const page = getPage(query);
  const [request, periods] = await Promise.all([getPaymentPeriodRequest(id), listPaymentPeriods(id, page, PERIODS_PAGE_SIZE)]);
  if (!request) {
    notFound();
  }
  const canWrite = can(session.permissions, "PAYMENT_PERIOD", "WRITE");

  return (
    <>
      <PageHeader
        title="Configuración de cobro"
        backHref="/payment-periods"
        backLabel="Periodos de cobro"
        actions={
          canWrite && (
            <DeleteButton
              action={deletePaymentPeriodRequest.bind(null, id)}
              entityLabel="esta configuración de cobro"
              redirectTo="/payment-periods"
            />
          )
        }
      />
      <SummaryCard
        value={<Money value={request.amount} />}
        subtitle={formatFrequency(request.daysToNextPayment)}
        facts={[
          { label: "Inicio", value: <DateText value={request.startDate} /> },
          { label: "Fechas generadas", value: periods.totalCount },
        ]}
      />
      <div className="flex flex-col gap-6">
        <PaymentPeriodRequestForm request={request} readOnly={!canWrite} />

        <Card className="gap-4">
          <CardHeader>
            <CardTitle>Fechas de cobro generadas</CardTitle>
          </CardHeader>
          <CardContent>
            {periods.items.length === 0 ? (
              <EmptyState
                icon={CalendarClock}
                title="Aún no hay fechas generadas"
                description="El servicio de programación las genera automáticamente a partir de la fecha de inicio."
                className="border-0 py-6"
              />
            ) : (
              <ul className="grid gap-x-8 md:grid-cols-2 lg:grid-cols-3">
                {periods.items.map((period) => (
                  <li key={period.id} className="flex min-h-11 items-center justify-between gap-4 border-b">
                    <DateText value={period.paymentDate} className="font-medium" />
                    <span className="text-sm text-muted-foreground">{formatWeekday(period.paymentDate ?? "")}</span>
                  </li>
                ))}
              </ul>
            )}
            {/* The total is already in the summary. */}
            {(page > 1 || periods.totalCount > PERIODS_PAGE_SIZE) && (
              <Pagination
                page={page}
                pageSize={PERIODS_PAGE_SIZE}
                totalCount={periods.totalCount}
                pathname={`/payment-periods/${id}`}
                searchParams={query}
              />
            )}
          </CardContent>
        </Card>
      </div>
    </>
  );
}
