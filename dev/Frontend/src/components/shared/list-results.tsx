"use client";

import { usePathname, useSearchParams } from "next/navigation";
import { useNavigationTarget } from "./navigation";
import { ListContentSkeleton } from "./skeletons";

type ListResultsProps = Pick<React.ComponentProps<typeof ListContentSkeleton>, "rows" | "details" | "actions" | "footer"> & {
  children: React.ReactNode;
};

// A short or empty list says nothing about the next one.
const MIN_ROWS = 5;

/**
 * Rows of a list. With other tab, filter, search or page they are other records, so the silhouette
 * takes their place at once. The same list loaded again stays, dimmed (globals.css).
 */
export function ListResults({ children, rows = 0, ...shape }: ListResultsProps) {
  const pathname = usePathname();
  const search = useSearchParams().toString();
  const target = useNavigationTarget();
  const changes = target?.pathname === pathname && target.searchParams.toString() !== search;

  if (changes) {
    return <ListContentSkeleton rows={Math.max(rows, MIN_ROWS)} {...shape} />;
  }
  return <div data-results>{children}</div>;
}
