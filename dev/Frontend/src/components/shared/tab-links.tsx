"use client";

import Link from "@/components/shared/link";
import { cn } from "@/lib/utils";
import { useCurrentInView } from "./use-current-in-view";

export type TabLink = { value: string; label: string; href: string };

/**
 * Tabs that are real links, so the active tab lives in the URL (shareable, back button works).
 * The box never grows past the page: when the tabs do not fit, they slide inside it.
 */
export function TabLinks({ tabs, active, label }: { tabs: readonly TabLink[]; active: string; label: string }) {
  const listRef = useCurrentInView<HTMLUListElement>(active);

  return (
    <nav aria-label={label} className="mb-5 max-w-full rounded-lg bg-tabs p-1 sm:w-fit">
      <ul ref={listRef} className="flex gap-1 overflow-x-auto overscroll-x-contain rounded-md [scrollbar-width:none]">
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
