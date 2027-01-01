"use client";

import { useState } from "react";
import { Menu } from "lucide-react";
import { BrandSignature } from "@/components/shared/brand";
import Link from "@/components/shared/link";
import { useMenuPathname } from "@/components/shared/navigation";
import { Sheet, SheetContent, SheetDescription, SheetHeader, SheetTitle } from "@/components/ui/sheet";
import { HOME_ITEM, isActiveItem, isActivePath, visibleNavGroups, type NavGroup } from "@/lib/navigation";
import type { Permission } from "@/lib/permissions";
import { cn } from "@/lib/utils";
import { NavLinks } from "./nav-links";

const MAX_GROUP_TABS = 3;

const tabClass =
  "relative flex min-h-16 min-w-0 flex-1 flex-col items-center justify-center gap-1 px-0.5 text-xs font-medium text-muted-foreground transition-colors active:bg-secondary focus-visible:-outline-offset-2";
// Same fill, bolder text and short terracotta mark as the sidebar.
const activeClass =
  "bg-secondary font-semibold text-secondary-foreground before:absolute before:top-0 before:h-[3px] before:w-8 before:rounded-b-full before:bg-primary";

type BottomNavProps = {
  version: string;
  year: string;
  permissions: Permission[];
};

/** Mobile/tablet bottom navigation: Inicio, the first sections and a full menu. Charcoal, like the top bar. */
export function BottomNav({ version, year, permissions }: BottomNavProps) {
  const pathname = useMenuPathname();
  const [menuOpen, setMenuOpen] = useState(false);
  const groups = visibleNavGroups(permissions);
  const groupTabs = groups.slice(0, MAX_GROUP_TABS);
  const homeActive = isActivePath(pathname, HOME_ITEM.href);
  const isActiveGroup = (group: NavGroup) => group.items.some((item) => isActiveItem(pathname, item));
  // Groups without a tab of their own are reached from the menu, so the menu is marked.
  const menuActive = groups.slice(MAX_GROUP_TABS).some(isActiveGroup);

  return (
    <>
      <nav
        aria-label="Navegación inferior"
        data-page-edge="bottom"
        className="fixed inset-x-0 bottom-0 z-40 charcoal pb-[env(safe-area-inset-bottom)] lg:hidden print:hidden"
      >
        <div className="mx-auto flex max-w-xl">
          <Link
            href={HOME_ITEM.href}
            aria-current={homeActive ? "page" : undefined}
            className={cn(tabClass, homeActive && activeClass)}
          >
            <HOME_ITEM.icon className="size-5" aria-hidden />
            {HOME_ITEM.label}
          </Link>

          {groupTabs.map((group) => {
            const active = isActiveGroup(group);
            return (
              <Link
                key={group.id}
                href={group.items[0].href}
                aria-current={active ? "page" : undefined}
                className={cn(tabClass, active && activeClass)}
              >
                <group.icon className="size-5" aria-hidden />
                {group.label}
              </Link>
            );
          })}

          <button
            type="button"
            onClick={() => setMenuOpen(true)}
            aria-haspopup="dialog"
            aria-expanded={menuOpen}
            className={cn(tabClass, menuActive && activeClass)}
          >
            <Menu className="size-5" aria-hidden />
            Menú
          </button>
        </div>
      </nav>

      <Sheet open={menuOpen} onOpenChange={setMenuOpen}>
        <SheetContent
          side="bottom"
          className="gap-2 rounded-t-2xl charcoal data-[side=bottom]:border-t-0 pb-[env(safe-area-inset-bottom)]"
        >
          <SheetHeader className="px-5 pb-0">
            <SheetTitle>Menú</SheetTitle>
            <SheetDescription className="sr-only">Todas las secciones disponibles</SheetDescription>
          </SheetHeader>
          <div className="mx-auto w-full max-w-xl overflow-y-auto px-2 pb-4">
            <NavLinks groups={groups} onNavigate={() => setMenuOpen(false)} />
            <BrandSignature version={version} year={year} className="px-3 pt-6 pb-1" />
          </div>
        </SheetContent>
      </Sheet>
    </>
  );
}
