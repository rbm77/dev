import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Periodos de cobro"
      description="Cuánto se cobra a los estudiantes y cada cuánto."
      createButton
    />
  );
}
