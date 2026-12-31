import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Nueva exención específica"
      backHref="/exemptions/specific"
      backLabel="Exenciones específicas"
      sections={[4]}
    />
  );
}
