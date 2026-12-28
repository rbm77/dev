"use client";

import { createContext, useContext } from "react";
import type { Permission } from "@/lib/permissions";

const PermissionsContext = createContext<readonly Permission[]>([]);

type PermissionsProviderProps = { permissions: Permission[]; children: React.ReactNode };

/** Gives navigation components inside a page the permissions already loaded by the layout. */
export function PermissionsProvider({ permissions, children }: PermissionsProviderProps) {
  return <PermissionsContext value={permissions}>{children}</PermissionsContext>;
}

export function usePermissions(): readonly Permission[] {
  return useContext(PermissionsContext);
}
