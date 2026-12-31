import { DetailSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <DetailSkeleton
      backHref="/employees"
      backLabel="Empleados"
      summary="facts"
      facts={4}
      links={1}
      tabs
      sections={[6, { fields: ["half", "switch"] }, { fields: ["switch"] }]}
    />
  );
}
