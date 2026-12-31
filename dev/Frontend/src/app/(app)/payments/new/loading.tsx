import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Registrar pago"
      backHref="/payments"
      backLabel="Pagos"
      sections={[{ fields: ["wide", "half", "half", "hint"] }]}
    />
  );
}
