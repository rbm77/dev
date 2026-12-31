import { ListSkeleton } from "@/components/shared/skeletons";
import { ExemptionTabs } from "@/features/exemptions/components/exemption-tabs";

export default function Loading() {
  return (
    <ListSkeleton
      title="Exenciones periódicas"
      description="Descuentos en todas las fechas de cobro de un rango."
      createButton
      tabs={<ExemptionTabs />}
      details={false}
    />
  );
}
