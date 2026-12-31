import { ListSkeleton } from "@/components/shared/skeletons";

export default function Loading() {
  return (
    <ListSkeleton
      title="Solicitudes de pago"
      description="Valida y aprueba los comprobantes recibidos para registrar el pago."
      search="text"
      filters={2}
      footer
      rows={5}
    />
  );
}
