import { ListSkeleton } from "@/components/shared/skeletons";
import { TabLinks } from "@/components/shared/tab-links";
import { MAINTENANCE_TABS } from "@/features/maintenances/tabs";

export default function Loading() {
  return (
    <ListSkeleton
      title="Mantenimientos"
      description="Mantenimientos programados y realizados de la flota."
      createButton
      tabs={<TabLinks label="Estado de los mantenimientos" tabs={MAINTENANCE_TABS} />}
      filters={2}
    />
  );
}
