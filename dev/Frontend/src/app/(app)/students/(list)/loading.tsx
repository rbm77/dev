import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Estudiantes"
      description="Estudiantes que usan el transporte."
      createButton
      headerButton
      search="by"
      filters={3}
    />
  );
}
