import { FactsCard, ListSkeleton, Skeleton, TabsBone } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Integraciones"
      description="Canales por los que llegan los comprobantes de pago."
      createButton
      tabs={
        <Skeleton>
          <FactsCard facts={4} badges />
          <TabsBone />
        </Skeleton>
      }
      filters={1}
      rows={4}
    />
  );
}
