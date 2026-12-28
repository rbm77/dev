"use client";

import { useEffect, useRef } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import { isActiveItem, visibleNavGroups } from "@/lib/navigation";
import { cn } from "@/lib/utils";
import { usePermissions } from "./permissions-provider";

/**
 * Phones and tablets: links to the other sections of the current group, below the page title.
 * The bottom bar only opens the first section of each group. Large screens use the sidebar.
 */
export function SectionNav() {
  const pathname = usePathname();
  const groups = visibleNavGroups(usePermissions());
  const listRef = useRef<HTMLUListElement>(null);
  const group = groups.find(({ items }) => items.some((item) => isActiveItem(pathname, item)));

  // Bring the current section into view without moving the page.
  useEffect(() => {
    const list = listRef.current;
    const current = list?.querySelector<HTMLElement>("[aria-current]");
    if (list && current) {
      const offset = current.getBoundingClientRect().left - list.getBoundingClientRect().left;
      list.scrollLeft += offset - (list.clientWidth - current.offsetWidth) / 2;
    }
  }, [pathname]);

  if (!group || group.items.length < 2) {
    return null;
  }

  return (
    <nav aria-label={`Secciones de ${group.label}`} className="-mx-4 mb-4 border-b lg:hidden print:hidden">
      <ul ref={listRef} className="flex gap-5 overflow-x-auto px-4 [scrollbar-width:none]">
        {group.items.map((item) => {
          const active = isActiveItem(pathname, item);
          return (
            <li key={item.href} className="shrink-0">
              <Link
                href={item.href}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "relative flex min-h-11 items-center text-[0.9375rem] font-medium whitespace-nowrap text-muted-foreground focus-visible:-outline-offset-2",
                  active && "text-foreground after:absolute after:inset-x-0 after:bottom-0 after:h-0.5 after:bg-primary",
                )}
              >
                {item.label}
              </Link>
            </li>
          );
        })}
      </ul>
    </nav>
  );
}
