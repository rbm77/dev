import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Registrar gasto"
      backHref="/expenses"
      backLabel="Gastos"
      sections={[{ fields: ["half", "half", "wide", "text"] }]}
    />
  );
}
