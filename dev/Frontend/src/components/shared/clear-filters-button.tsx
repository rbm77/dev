"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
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
