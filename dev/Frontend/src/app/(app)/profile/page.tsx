import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { Avatar, AvatarFallback } from "@/components/ui/avatar";
import { Card, CardContent } from "@/components/ui/card";
import { getOwnUser } from "@/features/users/api";
import { ChangePasswordButton } from "@/features/users/components/change-password-button";
import { ProfileForm } from "@/features/users/components/profile-form";
import { initialsOf } from "@/features/users/initials";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";

export const metadata: Metadata = { title: "Mi perfil" };

export default async function ProfilePage() {
  const session = await verifySession();
  if (!can(session.permissions, "OWN_USER", "READ")) {
    return <NoAccess />;
  }

  const user = await getOwnUser(session.userId);
  if (!user) {
    notFound();
  }
  const canWrite = can(session.permissions, "OWN_USER", "WRITE");
  const username = user.username ?? "";
  const fullName = [user.name, user.lastName].filter(Boolean).join(" ") || username;

  return (
    <>
      <PageHeader title="Mi perfil" />
      <div className="flex flex-col gap-6">
        <Card>
          <CardContent className="gap-4 sm:flex-row sm:items-center sm:justify-between">
            <div className="flex min-w-0 items-center gap-3">
              <Avatar className="size-12">
                <AvatarFallback className="font-semibold text-foreground">
                  {initialsOf(user)}
                </AvatarFallback>
              </Avatar>
              <div className="min-w-0">
                <p className="font-heading text-lg leading-snug font-semibold break-words">{fullName}</p>
                <p className="text-sm break-all text-muted-foreground">{username}</p>
              </div>
            </div>
            {canWrite && <ChangePasswordButton className="w-full sm:w-auto" />}
          </CardContent>
        </Card>
        <ProfileForm user={user} readOnly={!canWrite} />
      </div>
    </>
  );
}
