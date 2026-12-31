import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Pago"
      backHref="/payments"
      backLabel="Pagos"
      facts={2}
      sections={[{ fields: ["wide", "half", "half", "hint"] }]}
    />
  );
}
