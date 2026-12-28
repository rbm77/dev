import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Card, CardContent } from "@/components/ui/card";
import { DeleteButton } from "@/components/shared/delete-button";
import { DateText, Money } from "@/components/shared/formatted";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { getStudentName } from "@/features/catalogs/lookups";
import { deletePayment } from "@/features/payments/actions";
import { getPayment } from "@/features/payments/api";
import { PaymentForm } from "@/features/payments/components/payment-form";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Pago" };

export default async function PaymentPage({ params }: PageProps<"/payments/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "PAYMENT", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const payment = await getPayment(id);
  if (!payment) {
    notFound();
  }
  const studentName = await getStudentName(payment.studentId);
  const studentLabel = studentName ?? `Estudiante #${payment.studentId}`;
  const canWrite = can(session.permissions, "PAYMENT", "WRITE");

  return (
    <>
      <PageHeader
        title="Pago"
        backHref="/payments"
        backLabel="Pagos"
        actions={canWrite && <DeleteButton action={deletePayment.bind(null, id)} entityLabel="este pago" redirectTo="/payments" />}
      />
      <Card className="mb-6">
        <CardContent className="gap-4 md:flex-row md:items-center md:justify-between">
          <div className="min-w-0">
            <p className="font-heading text-3xl leading-tight font-bold">
              <Money value={payment.amount} />
            </p>
            <p className="mt-1 font-medium break-words">
              {can(session.permissions, "STUDENT", "READ") ? (
                <Link
                  href={`/students/${payment.studentId}`}
                  className="text-link underline-offset-4 hover:underline"
                >
                  {studentLabel}
                </Link>
              ) : (
                studentLabel
              )}
            </p>
          </div>
          <dl className="flex flex-wrap gap-x-10 gap-y-3 border-t pt-4 md:border-0 md:pt-0">
            <div>
              <dt className="text-sm text-muted-foreground">Fecha del pago</dt>
              <dd>
                <DateText value={payment.date} />
              </dd>
            </div>
            <div className="min-w-0">
              <dt className="text-sm text-muted-foreground">Referencia</dt>
              <dd className="break-all tabular-nums">{payment.receiptReference || "No indica"}</dd>
            </div>
          </dl>
        </CardContent>
      </Card>
      <PaymentForm payment={payment} studentLabel={studentName} readOnly={!canWrite} />
    </>
  );
}
