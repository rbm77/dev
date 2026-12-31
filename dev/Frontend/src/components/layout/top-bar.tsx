import { Brand } from "@/components/shared/brand";
import Link from "@/components/shared/link";
import { NavigationLine } from "@/components/shared/navigation";
import { can, type Permission } from "@/lib/permissions";
import { UserMenu } from "./user-menu";

type TopBarProps = {
  name: string;
  initials: string;
  username: string;
  permissions: Permission[];
};

export function TopBar({ name, initials, username, permissions }: TopBarProps) {
  return (
    <header data-page-edge="top" className="sticky top-0 z-30 print:hidden pt-[env(safe-area-inset-top)] charcoal">
      <div className="flex h-14 items-center justify-between gap-3 px-4 lg:h-16 lg:justify-end lg:px-8">
        <Link href="/" aria-label="Ir al inicio" className="rounded-md lg:hidden">
          <Brand />
        </Link>
        <UserMenu name={name} initials={initials} username={username} canViewProfile={can(permissions, "OWN_USER", "READ")} />
      </div>
      <NavigationLine />
    </header>
  );
}
