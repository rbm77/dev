import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Vehículos"
      description="Flota de buses y vehículos de la empresa."
      createButton
      search="by"
      filters={1}
    />
  );
}
