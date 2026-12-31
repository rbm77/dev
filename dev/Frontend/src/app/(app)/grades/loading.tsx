import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Grados"
      description="Niveles escolares de los estudiantes."
      createButton
      search="text"
      details={false}
      actions={2}
    />
  );
}
