import { CardSkeleton, PageSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <PageSkeleton
      title="Códigos QR de estudiantes"
      description="Genera códigos para identificar a cada estudiante al abordar."
      backHref="/students"
      backLabel="Estudiantes"
    >
      <CardSkeleton lines={4} />
    </PageSkeleton>
  );
}
