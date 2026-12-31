"use client";

import { ChevronDown, LogOut, UserCog } from "lucide-react";
import Link from "@/components/shared/link";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuLabel,
  DropdownMenuSeparator,
  DropdownMenuTrigger,
} from "@/components/ui/dropdown-menu";
import { BusyLabel, useBusyAction } from "@/components/shared/busy";
import { logout } from "@/features/auth/actions";

type UserMenuProps = {
  /** Name of the user; the username only shows inside the menu. */
  name: string;
  initials: string;
  username: string;
  canViewProfile: boolean;
};

export function UserMenu({ name, initials, username, canViewProfile }: UserMenuProps) {
  const [leaving, startLogout] = useBusyAction();

  return (
    <DropdownMenu>
      <DropdownMenuTrigger asChild>
        <Button variant="ghost" className="-mr-1 h-10 gap-2.5 rounded-full px-1 sm:-mr-3 sm:pr-3" aria-label="Menú de usuario">
          <Avatar className="size-8 after:hidden">
            <AvatarFallback className="bg-foreground text-xs font-semibold text-background">{initials}</AvatarFallback>
          </Avatar>
          <span className="hidden max-w-40 truncate text-sm font-medium sm:inline">{name}</span>
          <ChevronDown className="hidden text-muted-foreground sm:block" aria-hidden />
        </Button>
      </DropdownMenuTrigger>
      <DropdownMenuContent align="end" className="w-60">
        <DropdownMenuLabel className="font-normal">
          <span className="block text-xs text-muted-foreground">Sesión iniciada como</span>
          <span className="block truncate font-medium">{username}</span>
        </DropdownMenuLabel>
        <DropdownMenuSeparator />
        {canViewProfile && (
          <DropdownMenuItem asChild className="py-2.5 md:py-1.5">
            <Link href="/profile">
              <UserCog aria-hidden />
              Mi perfil
            </Link>
          </DropdownMenuItem>
        )}
        <DropdownMenuItem
          variant="destructive"
          className="py-2.5 md:py-1.5"
          onSelect={(event) => {
            // The menu stays open to show the progress.
            event.preventDefault();
            startLogout(() => logout());
          }}
        >
          <LogOut aria-hidden />
          <BusyLabel busy={leaving} label="Cerrar sesión" busyLabel="Saliendo…" className="justify-items-start" />
        </DropdownMenuItem>
      </DropdownMenuContent>
    </DropdownMenu>
  );
}
