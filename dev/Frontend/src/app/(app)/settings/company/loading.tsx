import { FormSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <FormSkeleton
      title="Empresa"
      description="Datos de contacto y forma de aprobar los pagos."
      sections={[
        { fields: ["wide", "half", "half"], description: 1 },
        { fields: ["switch"], description: 2 },
      ]}
    />
  );
}
