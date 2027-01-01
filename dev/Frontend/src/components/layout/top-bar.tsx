import { Brand } from "@/components/shared/brand";
import Link from "@/components/shared/link";
import { NavigationLine } from "@/components/shared/navigation";
import { can, type Permission } from "@/lib/permissions";
import { UserMenu } from "./user-menu";

type TopBarProps = {
  companyName?: string;
  name: string;
  initials: string;
  username: string;
  permissions: Permission[];
};

export function TopBar({ companyName, name, initials, username, permissions }: TopBarProps) {
  return (
    <header data-page-edge="top" className="sticky top-0 z-30 print:hidden pt-[env(safe-area-inset-top)] charcoal">
      <div className="flex h-14 items-center justify-between gap-3 px-4 lg:h-16 lg:justify-end lg:px-8">
        {/* The touch covers some space around the icon and the name, without moving them. */}
        <Link
          href="/"
          aria-label="Ir al inicio"
          className="-mx-2.5 flex min-h-11 min-w-0 items-center rounded-lg px-2.5 lg:hidden"
        >
          <Brand name={companyName} />
        </Link>
        <UserMenu name={name} initials={initials} username={username} canViewProfile={can(permissions, "OWN_USER", "READ")} />
      </div>
      <NavigationLine />
    </header>
  );
}
