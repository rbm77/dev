import { ListSkeleton } from "@/components/shared/skeletons";
import { TabLinks } from "@/components/shared/tab-links";
import { CUSTOM_TRANSPORT_TABS } from "@/features/custom-transports/tabs";

export default function Loading() {
  return (
    <ListSkeleton
      title="Transportes especiales"
      description="Servicios fuera de las rutas regulares (excursiones, eventos)."
      createButton
      tabs={<TabLinks label="Estado de los transportes" tabs={CUSTOM_TRANSPORT_TABS} />}
      filters={2}
    />
  );
}
