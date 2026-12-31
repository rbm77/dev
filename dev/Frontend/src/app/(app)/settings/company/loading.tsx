import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Empresa"
      description="Datos de contacto y forma de aprobar los pagos."
      sections={[3, 2]}
    />
  );
}
