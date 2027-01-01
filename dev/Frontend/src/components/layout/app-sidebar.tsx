"use client";

import { Brand, BrandSignature } from "@/components/shared/brand";
import Link from "@/components/shared/link";
import { visibleNavGroups } from "@/lib/navigation";
import type { Permission } from "@/lib/permissions";
import { NavLinks } from "./nav-links";

type AppSidebarProps = {
  companyName?: string;
  version: string;
  year: string;
  permissions: Permission[];
};

/** Fixed navigation column for large screens (lg and up). Charcoal, as one piece with the top bar. */
export function AppSidebar({ companyName, version, year, permissions }: AppSidebarProps) {
  const groups = visibleNavGroups(permissions);

  return (
    <aside className="sticky top-0 hidden h-dvh w-64 shrink-0 flex-col charcoal lg:flex print:hidden">
      <div className="flex h-16 shrink-0 items-center px-5">
        <Link href="/" aria-label="Ir al inicio" className="min-w-0 rounded-md">
          <Brand name={companyName} />
        </Link>
      </div>
      {/* The signature scrolls with the options and, when they are few, rests at the bottom of the screen. */}
      <div className="flex min-h-0 flex-1 flex-col overflow-y-auto px-3 pt-4 pb-5">
        <NavLinks groups={groups} />
        <BrandSignature version={version} year={year} className="mt-auto shrink-0 px-2 pt-8" />
      </div>
    </aside>
  );
}
