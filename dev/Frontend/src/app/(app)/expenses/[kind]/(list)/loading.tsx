import { ListSkeleton } from "@/components/shared/skeletons";
import { TabLinks } from "@/components/shared/tab-links";
import { EXPENSE_TABS } from "@/features/expenses/kinds";

export default function Loading() {
  return (
    <ListSkeleton
      title="Gastos"
      description="Egresos de la operación por categoría."
      createButton
      tabs={<TabLinks label="Categorías de gastos" tabs={EXPENSE_TABS} />}
      filters={1}
    />
  );
}
