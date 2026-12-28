"use client";

import { Button } from "@/components/ui/button";
import { ConfirmDialog } from "@/components/shared/confirm-dialog";
import { formatMoney } from "@/lib/format";
import { cn } from "@/lib/utils";
import { approvePaymentRequest, rejectPaymentRequest, validatePaymentRequest } from "../actions";
import type { PaymentRequest } from "../types";

// Every action has the same size, whatever its text.
const actionClass = "h-10 w-20 px-0 md:h-9 xl:h-8";

/** Validate → approve (creates the payment), or reject (deletes the request). */
export function PaymentRequestActions({ request }: { request: PaymentRequest }) {
  const summary = request.receiptReference
    ? `${formatMoney(request.amount)} · referencia ${request.receiptReference}`
    : `${formatMoney(request.amount)} · sin referencia`;

  return (
    <>
      {/* The keys close the dialog when the request changes state, e.g. when it goes back to pending. */}
      {request.isValidated ? (
        <ConfirmDialog
          key="approve"
          trigger={
            <Button size="sm" variant="outline" className={actionClass}>
              Aprobar
            </Button>
          }
          title="¿Aprobar esta solicitud?"
          description={`Se registrará el pago (${summary}) y la solicitud dejará de aparecer en esta lista.`}
          confirmLabel="Aprobar y registrar pago"
          action={() => approvePaymentRequest(request.id, request.receiptReference)}
          successMessage="Pago registrado."
          successLink={(paymentId) =>
            typeof paymentId === "number" && paymentId > 0 ? { href: `/payments/${paymentId}`, label: "Ver pago" } : null
          }
        />
      ) : (
        <ConfirmDialog
          key="validate"
          trigger={
            <Button size="sm" variant="outline" className={actionClass}>
              Validar
            </Button>
          }
          title="¿Validar esta solicitud?"
          description={`Confirma que el comprobante (${summary}) es correcto. Si la empresa tiene la aprobación automática activa, el pago se registrará en este mismo paso.`}
          confirmLabel="Validar"
          action={() => validatePaymentRequest(request.id, request.receiptReference)}
          successMessage="Solicitud validada."
          warningMessage={(data) =>
            (data as { approvalFailed: boolean }).approvalFailed
              ? "La solicitud quedó validada, pero no se pudo registrar el pago. Intenta aprobarla más tarde."
              : null
          }
        />
      )}
      <ConfirmDialog
        trigger={
          <Button
            size="sm"
            variant="ghost"
            className={cn(actionClass, "text-destructive hover:text-destructive")}
            aria-label={`Rechazar ${summary}`}
          >
            Rechazar
          </Button>
        }
        title="¿Rechazar esta solicitud?"
        description={`La solicitud (${summary}) se eliminará y no se registrará ningún pago.`}
        confirmLabel="Rechazar"
        destructive
        action={() => rejectPaymentRequest(request.id)}
        successMessage="Solicitud rechazada."
      />
    </>
  );
}
