import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      title="Transporte especial"
      backHref="/custom-transports"
      backLabel="Transportes especiales"
      headerRows={1}
      facts={4}
      sections={[{ fields: ["text", "half", "half"] }, 2]}
    />
  );
}
