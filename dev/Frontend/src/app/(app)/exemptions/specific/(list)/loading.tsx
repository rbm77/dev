import { ListSkeleton } from "@/components/shared/skeletons";
import { ExemptionTabs } from "@/features/exemptions/components/exemption-tabs";

export default function Loading() {
  return (
    <ListSkeleton
      title="Exenciones específicas"
      description="Descuentos en una sola fecha de cobro."
      createButton
      tabs={<ExemptionTabs />}
      details={false}
      filters={1}
    />
  );
}
