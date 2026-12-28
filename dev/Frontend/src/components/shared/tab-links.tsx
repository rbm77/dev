"use client";

import Link from "next/link";
import { cn } from "@/lib/utils";
import { useCurrentInView } from "./use-current-in-view";

export type TabLink = { value: string; label: string; href: string };

/** Tabs that are real links, so the active tab lives in the URL (shareable, back button works). */
export function TabLinks({ tabs, active, label }: { tabs: readonly TabLink[]; active: string; label: string }) {
  const navRef = useCurrentInView<HTMLElement>(active);

  return (
    <nav ref={navRef} aria-label={label} className="mb-5 -mx-4 overflow-x-auto px-4 [scrollbar-width:none] lg:mx-0 lg:px-0">
      <ul className="inline-flex min-w-full gap-1 rounded-lg bg-muted p-1 sm:min-w-0">
        {tabs.map((tab) => {
          const isActive = tab.value === active;
          return (
            <li key={tab.value} className="flex-1 sm:flex-none">
              <Link
                href={tab.href}
                aria-current={isActive ? "page" : undefined}
                scroll={false}
                className={cn(
                  "flex min-h-11 items-center justify-center rounded-md px-4 text-[0.9375rem] font-medium whitespace-nowrap text-muted-foreground transition-colors hover:text-foreground md:min-h-9",
                  isActive && "bg-card text-foreground ring-1 ring-border",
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
