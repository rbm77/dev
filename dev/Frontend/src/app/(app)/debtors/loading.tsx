import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Deudores"
      description="Saldo pendiente según los cobros, exenciones, vacaciones y pagos."
      filters={2}
    />
  );
}
