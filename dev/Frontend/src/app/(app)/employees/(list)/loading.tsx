import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Empleados"
      description="Personal de la empresa, incluidos los conductores."
      createButton
      search="by"
      filters={1}
    />
  );
}
