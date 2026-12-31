import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Programar transporte especial"
      backHref="/custom-transports"
      backLabel="Transportes especiales"
      sections={[4, 2]}
    />
  );
}
