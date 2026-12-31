import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nueva configuración de cobro"
      backHref="/payment-periods"
      backLabel="Periodos de cobro"
      sections={[{ fields: ["half", "hint", "half"], description: 2 }]}
    />
  );
}
