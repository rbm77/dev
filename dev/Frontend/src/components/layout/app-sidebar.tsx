"use client";

import Link from "next/link";
import { Brand } from "@/components/shared/brand";
import { visibleNavGroups } from "@/lib/navigation";
import type { Permission } from "@/lib/permissions";
import { NavLinks } from "./nav-links";

/** Fixed navigation column for large screens (lg and up). Its header continues the charcoal top bar. */
export function AppSidebar({ permissions }: { permissions: Permission[] }) {
  const groups = visibleNavGroups(permissions);

  return (
    <aside className="sticky top-0 hidden h-dvh w-64 shrink-0 flex-col bg-card lg:flex print:hidden">
      <div className="charcoal flex h-16 shrink-0 items-center px-5">
        <Link href="/" aria-label="Ir al inicio" className="rounded-md">
          <Brand />
        </Link>
      </div>
      <div className="flex-1 overflow-y-auto border-r px-3 pt-4 pb-6 [scrollbar-color:var(--border)_transparent] [scrollbar-width:thin]">
        <NavLinks groups={groups} />
      </div>
    </aside>
  );
}
