import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Mantenimiento"
      backHref="/maintenances"
      backLabel="Mantenimientos"
      headerRows={2}
      facts={2}
      sections={[{ fields: ["wide", "half", "half", "text"] }]}
    />
  );
}
