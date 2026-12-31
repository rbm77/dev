"use client";

import { usePathname, useSearchParams } from "next/navigation";
import { useNavigationTarget } from "./navigation";

type TabPanelProps = {
  /** Silhouette of each tab, by the `tab` param of its address ("" for the one without it). */
  skeletons: Readonly<Record<string, React.ReactNode>>;
  children: React.ReactNode;
};

/** Content of the tabs of a page (`?tab=`): another tab shows its silhouette at once. */
export function TabPanel({ skeletons, children }: TabPanelProps) {
  const pathname = usePathname();
  const current = useSearchParams().get("tab") ?? "";
  const target = useNavigationTarget();
  const next = target?.pathname === pathname ? (target.searchParams.get("tab") ?? "") : current;

  return next === current ? children : (skeletons[next] ?? children);
}
