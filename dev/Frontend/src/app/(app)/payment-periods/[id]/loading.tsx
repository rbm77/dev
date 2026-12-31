import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Configuración de cobro"
      backHref="/payment-periods"
      backLabel="Periodos de cobro"
      facts={2}
      sections={[3]}
    />
  );
}
