import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nueva exención periódica"
      backHref="/exemptions/periodic"
      backLabel="Exenciones periódicas"
      sections={[5]}
    />
  );
}
