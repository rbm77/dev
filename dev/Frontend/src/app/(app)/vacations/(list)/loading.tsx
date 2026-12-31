import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Vacaciones"
      description="Periodos sin servicio. No se cobran las fechas que caen dentro."
      createButton
    />
  );
}
