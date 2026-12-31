"use client";

import Link from "@/components/shared/link";
import { useMenuPathname } from "@/components/shared/navigation";
import { useCurrentInView } from "@/components/shared/use-current-in-view";
import { isActiveItem, visibleNavGroups } from "@/lib/navigation";
import { cn } from "@/lib/utils";
import { usePermissions } from "./permissions-provider";

/**
 * Phones and tablets: links to the other sections of the current group, below the page title.
 * The row stays inside the page margins and the links slide inside it.
 * Each link has room at its sides, so the touch feedback is wider than the word.
 * The bottom bar only opens the first section of each group. Large screens use the sidebar.
 */
export function SectionNav() {
  const pathname = useMenuPathname();
  const groups = visibleNavGroups(usePermissions());
  const listRef = useCurrentInView<HTMLUListElement>(pathname);
  const group = groups.find(({ items }) => items.some((item) => isActiveItem(pathname, item)));

  if (!group || group.items.length < 2) {
    return null;
  }

  return (
    <nav aria-label={`Secciones de ${group.label}`} className="mb-4 border-b lg:hidden print:hidden">
      <ul ref={listRef} className="flex overflow-x-auto overscroll-x-contain">
        {group.items.map((item) => {
          const active = isActiveItem(pathname, item);
          return (
            <li key={item.href} className="shrink-0">
              <Link
                href={item.href}
                aria-current={active ? "page" : undefined}
                className={cn(
                  "relative flex min-h-11 items-center rounded-t-md px-2.5 text-[0.9375rem] font-medium whitespace-nowrap text-muted-foreground focus-visible:-outline-offset-2",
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
