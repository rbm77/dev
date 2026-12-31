import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      backHref="/students"
      backLabel="Estudiantes"
      summary="facts"
      facts={3}
      links={2}
      tabs
      sections={[4, { fields: ["half", "half", "switch"] }]}
    />
  );
}
