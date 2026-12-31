"use client";

import { useEffect, useState } from "react";
import { useAppRouter } from "@/components/shared/navigation";
import { Dialog, DialogDescription, DialogFooter, DialogHeader, DialogTitle } from "@/components/ui/dialog";
import { ResponsiveDialogContent } from "@/components/shared/responsive-dialog";
import type { SmsDeviceLinkCode } from "../types";

/** The first code links the phone; the next ones open the settings of the app. */
export function linkCodeActionLabel(isLinked: boolean): string {
  return isLinked ? "Generar acceso" : "Vincular dispositivo";
}

type SmsDeviceCodeDialogProps = {
  code: SmsDeviceLinkCode;
  description: string;
  isLinked: boolean;
  open: boolean;
  onOpenChange: (open: boolean) => void;
};

/** Code for the phone. It does not know when the code is used: the list reloads when the user closes it. */
export function SmsDeviceCodeDialog({ code, description, isLinked, open, onOpenChange }: SmsDeviceCodeDialogProps) {
  const router = useAppRouter();
  const title = linkCodeActionLabel(isLinked);

  function changeOpen(value: boolean) {
    onOpenChange(value);
    if (!value) router.refresh();
  }

  return (
    <Dialog open={open} onOpenChange={changeOpen}>
      <ResponsiveDialogContent>
        <DialogHeader>
          <DialogTitle>{title}</DialogTitle>
          <DialogDescription className="break-words">
            {description} · ID {code.id}
          </DialogDescription>
        </DialogHeader>
        {code.qrCodeBase64 && (
          // eslint-disable-next-line @next/next/no-img-element -- generated data URL, nothing to optimize
          <img
            src={`data:image/png;base64,${code.qrCodeBase64}`}
            alt="Código QR para leer con la app del teléfono"
            className="mx-auto aspect-square w-full max-w-48"
          />
        )}
        <CodeDetails key={code.linkCode} code={code} actionLabel={title} />
        <DialogFooter showCloseButton />
      </ResponsiveDialogContent>
    </Dialog>
  );
}

function CodeDetails({ code, actionLabel }: { code: SmsDeviceLinkCode; actionLabel: string }) {
  const remaining = useCountdown(code.expiresInSeconds);

  return (
    <div>
      <dl className="divide-y border-y text-base tabular-nums">
        <Detail label="Código">{code.linkCode}</Detail>
        <Detail label="Dirección">{code.apiUrl}</Detail>
        <Detail label="Vence en">
          {remaining > 0 ? (
            `${Math.floor(remaining / 60)}:${String(remaining % 60).padStart(2, "0")}`
          ) : (
            <span className="text-destructive">Vencido</span>
          )}
        </Detail>
      </dl>
      <p role="status" className="text-sm text-pretty text-muted-foreground not-empty:pt-3">
        {remaining === 0 && `Este código ya no sirve. Cierra la ventana y pulsa «${actionLabel}» en la lista para obtener otro.`}
      </p>
    </div>
  );
}

function Detail({ label, children }: { label: string; children: React.ReactNode }) {
  return (
    <div className="flex justify-between gap-4 py-2">
      <dt className="shrink-0 text-muted-foreground">{label}</dt>
      <dd className="min-w-0 text-right font-medium break-words">{children}</dd>
    </div>
  );
}

/** Seconds left, starting when the component mounts. */
function useCountdown(seconds: number): number {
  const [remaining, setRemaining] = useState(seconds);

  useEffect(() => {
    // Measured against the clock because browsers slow the timers down in background tabs.
    const deadline = Date.now() + seconds * 1000;
    const timer = setInterval(() => {
      const left = Math.max(0, Math.ceil((deadline - Date.now()) / 1000));
      setRemaining(left);
      if (left === 0) clearInterval(timer);
    }, 250);
    return () => clearInterval(timer);
  }, [seconds]);

  return remaining;
}
