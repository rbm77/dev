import { AppSidebar } from "@/components/layout/app-sidebar";
import { PermissionsProvider } from "@/components/layout/permissions-provider";
import { BottomNav } from "@/components/layout/bottom-nav";
import { PageContent } from "@/components/layout/page-content";
import { TopBar } from "@/components/layout/top-bar";
import { getCompanyName } from "@/features/company/company-name";
import { getDisplayName } from "@/features/users/display-name";
import { todayIso } from "@/lib/dates";
import { verifySession } from "@/lib/session";
import { version } from "../../../package.json";

export default async function AppLayout({ children }: Readonly<{ children: React.ReactNode }>) {
  // Only the names and permissions reach client components, never the token.
  const { username, permissions } = await verifySession();
  const [{ name, initials }, companyName] = await Promise.all([getDisplayName(), getCompanyName()]);
  const year = todayIso().slice(0, 4);

  return (
    <div className="flex min-h-dvh">
      <AppSidebar companyName={companyName} version={version} year={year} permissions={permissions} />
      <div className="flex min-w-0 flex-1 flex-col">
        <TopBar
          companyName={companyName}
          name={name}
          initials={initials}
          username={username}
          permissions={permissions}
        />
        <main className="mx-auto w-full max-w-6xl flex-1 px-4 pt-5 pb-[calc(5.5rem+env(safe-area-inset-bottom))] lg:px-8 lg:pt-8 lg:pb-10">
          <PermissionsProvider permissions={permissions}>
            <PageContent>{children}</PageContent>
          </PermissionsProvider>
        </main>
        <BottomNav version={version} year={year} permissions={permissions} />
      </div>
    </div>
  );
}
