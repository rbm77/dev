import { CardSkeleton, PageSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <PageSkeleton
      title="Proceso crítico"
      description="Usuarios que pueden modificar o eliminar registros sensibles."
    >
      <CardSkeleton lines={4} />
      <CardSkeleton lines={4} className="mt-4" />
    </PageSkeleton>
  );
}
