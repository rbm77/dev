import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      backHref="/expenses"
      backLabel="Gastos"
      facts={2}
      sections={[{ fields: ["half", "half", "wide", "text"] }]}
    />
  );
}
