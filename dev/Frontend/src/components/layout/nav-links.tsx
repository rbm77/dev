"use client";

import Link from "@/components/shared/link";
import { useMenuPathname } from "@/components/shared/navigation";
import { HOME_ITEM, isActiveItem, isActivePath, type NavGroup } from "@/lib/navigation";
import { cn } from "@/lib/utils";

type NavLinksProps = {
  groups: readonly NavGroup[];
  /** Called after a link is chosen (closes the mobile menu). */
  onNavigate?: () => void;
};

const linkClass =
  "relative flex min-h-11 items-center gap-3 rounded-md px-3 py-1.5 text-[0.9375rem] leading-tight font-medium text-foreground/85 transition-colors hover:bg-accent hover:text-accent-foreground focus-visible:-outline-offset-2 lg:min-h-9 lg:text-sm";
// The short terracotta mark, the fill and the bolder text tell where the user is.
const activeClass =
  "bg-secondary font-semibold text-secondary-foreground hover:bg-secondary hover:text-secondary-foreground before:absolute before:inset-y-2 before:left-0 before:w-[3px] before:rounded-full before:bg-primary";

/** Grouped navigation shared by the desktop sidebar (one column) and the mobile menu (two columns). */
export function NavLinks({ groups, onNavigate }: NavLinksProps) {
  const pathname = useMenuPathname();
  const homeActive = isActivePath(pathname, HOME_ITEM.href);

  return (
    <nav aria-label="Navegación principal" className="grid grid-cols-2 gap-x-2 gap-y-4 lg:grid-cols-1 lg:gap-y-5">
      <Link
        href={HOME_ITEM.href}
        onClick={onNavigate}
        aria-current={homeActive ? "page" : undefined}
        className={cn(linkClass, "col-span-full", homeActive && activeClass)}
      >
        <HOME_ITEM.icon className="size-4 shrink-0" aria-hidden />
        {HOME_ITEM.label}
      </Link>

      {groups.map((group) => (
        // On phones, groups with a single section share a row.
        <div key={group.id} className={cn(group.items.length > 1 && "col-span-full")}>
          <p className="px-3 pb-1 text-sm text-muted-foreground lg:text-[0.8125rem]">{group.label}</p>
          <ul className={cn("grid gap-x-2 gap-y-0.5 lg:grid-cols-1", group.items.length > 1 && "grid-cols-2")}>
            {group.items.map((item) => {
              const active = isActiveItem(pathname, item);
              return (
                <li key={item.href}>
                  <Link
                    href={item.href}
                    onClick={onNavigate}
                    aria-current={active ? "page" : undefined}
                    className={cn(linkClass, active && activeClass)}
                  >
                    <item.icon className={cn("size-4 shrink-0 max-lg:hidden", !active && "text-muted-foreground")} aria-hidden />
                    {item.label}
                  </Link>
                </li>
              );
            })}
          </ul>
        </div>
      ))}
    </nav>
  );
}
