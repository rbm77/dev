import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      backHref="/settings/users"
      backLabel="Usuarios"
      summary="facts"
      facts={3}
      sections={[6, { fields: ["half", "half", "switch"], description: 2 }]}
    />
  );
}
