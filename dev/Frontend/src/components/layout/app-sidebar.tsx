"use client";

import { Brand } from "@/components/shared/brand";
import Link from "@/components/shared/link";
import { visibleNavGroups } from "@/lib/navigation";
import type { Permission } from "@/lib/permissions";
import { NavLinks } from "./nav-links";

/** Fixed navigation column for large screens (lg and up). Charcoal, as one piece with the top bar. */
export function AppSidebar({ permissions }: { permissions: Permission[] }) {
  const groups = visibleNavGroups(permissions);

  return (
    <aside className="sticky top-0 hidden h-dvh w-64 shrink-0 flex-col charcoal lg:flex print:hidden">
      <div className="flex h-16 shrink-0 items-center px-5">
        <Link href="/" aria-label="Ir al inicio" className="rounded-md">
          <Brand />
        </Link>
      </div>
      <div className="flex-1 overflow-y-auto px-3 pt-4 pb-6 [scrollbar-color:transparent_transparent] focus-within:[scrollbar-color:var(--border)_transparent] hover:[scrollbar-color:var(--border)_transparent] [scrollbar-width:thin]">
        <NavLinks groups={groups} />
      </div>
    </aside>
  );
}
