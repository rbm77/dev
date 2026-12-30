"use client";

import { usePathname } from "next/navigation";
import Link from "@/components/shared/link";
import { Button } from "@/components/ui/button";

/** Way out of a list left empty by its filters: the same page without any of them. */
export function ClearFiltersButton() {
  return (
    <Button asChild variant="outline">
      <Link href={usePathname()} replace scroll={false}>
        Limpiar filtros
      </Link>
    </Button>
  );
}
