"use client";

import Link from "@/components/shared/link";
import { usePathname, useSearchParams } from "next/navigation";
import { useNavigationTarget } from "@/components/shared/navigation";
import { cn } from "@/lib/utils";
import { useCurrentInView } from "./use-current-in-view";

export type TabLink = { value: string; label: string; href: string };

type TabLinksProps = {
  tabs: readonly TabLink[];
  /** Tab on the screen. The silhouettes leave it out and it comes from the address. */
  active?: string;
  label: string;
};

/** Tab an address belongs to. The filters of the list do not matter, only the params of the tabs. */
function findTab(tabs: readonly TabLink[], pathname: string, params: URLSearchParams): string | undefined {
  const matches = tabs
    .map((tab) => {
      const [path, query = ""] = tab.href.split("?");
      const own = [...new URLSearchParams(query)];
      return { value: tab.value, path, own };
    })
    .filter(({ path, own }) => path === pathname && own.every(([name, value]) => params.get(name) === value))
    .sort((a, b) => b.own.length - a.own.length);
  return matches[0]?.value;
}

/**
 * Tabs that are real links, so the active tab lives in the URL (shareable, back button works).
 * The tab that was pressed is marked at once, before its content arrives.
 * The box never grows past the page: when the tabs do not fit, they slide inside it.
 */
export function TabLinks({ tabs, active: current, label }: TabLinksProps) {
  const pathname = usePathname();
  const search = useSearchParams().toString();
  const target = useNavigationTarget();
  const active =
    (target && findTab(tabs, target.pathname, target.searchParams)) ??
    current ??
    findTab(tabs, pathname, new URLSearchParams(search)) ??
    "";
  const listRef = useCurrentInView<HTMLUListElement>(active);

  return (
    <nav aria-label={label} className="mb-5 max-w-full rounded-lg bg-tabs p-1 sm:w-fit">
      <ul ref={listRef} className="flex gap-1 overflow-x-auto overscroll-x-contain rounded-md">
        {tabs.map((tab) => {
          const isActive = tab.value === active;
          return (
            <li key={tab.value} className="flex-[1_0_auto] sm:flex-none">
              <Link
                href={tab.href}
                aria-current={isActive ? "page" : undefined}
                scroll={false}
                className={cn(
                  "flex min-h-11 items-center justify-center rounded-md px-4 text-[0.9375rem] font-medium whitespace-nowrap text-muted-foreground transition-colors hover:text-foreground focus-visible:-outline-offset-2 md:min-h-9",
                  isActive && "bg-card text-foreground ring-1 ring-border ring-inset",
                )}
              >
                {tab.label}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
