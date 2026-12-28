import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Card, CardContent } from "@/components/ui/card";
import { DeleteButton } from "@/components/shared/delete-button";
import { NoAccess } from "@/components/shared/no-access";
import { PageHeader } from "@/components/shared/page-header";
import { ActiveBadge } from "@/components/shared/status-badge";
import { getRoleOptions, labelOf, toLabelMap } from "@/features/catalogs/lookups";
import { deleteUser } from "@/features/users/actions";
import { getUser } from "@/features/users/api";
import { UserForm } from "@/features/users/components/user-form";
import { fullName } from "@/lib/format";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";
import { parseId } from "@/lib/validation";

export const metadata: Metadata = { title: "Usuario" };

export default async function UserPage({ params }: PageProps<"/settings/users/[id]">) {
  const session = await verifySession();
  if (!can(session.permissions, "USER", "READ")) {
    return <NoAccess />;
  }
  const id = parseId((await params).id);
  if (!id) {
    notFound();
  }
  const [user, roleOptions] = await Promise.all([getUser(id), getRoleOptions()]);
  if (!user) {
    notFound();
  }
  const canWrite = can(session.permissions, "USER", "WRITE");
  const name = fullName(user.name, user.lastName);
  const facts = [
    { label: "Rol", value: labelOf(toLabelMap(roleOptions), user.roleId) },
    { label: "Usuario", value: user.username ?? "—" },
    { label: "Estado", value: <ActiveBadge active={user.isActive} /> },
  ];

  return (
    <>
      <PageHeader
        title={name}
        backHref="/settings/users"
        backLabel="Usuarios"
        actions={
          canWrite && (
            <DeleteButton action={deleteUser.bind(null, user.id)} entityLabel={`el usuario ${name}`} redirectTo="/settings/users" />
          )
        }
      />
      <Card className="mb-5">
        <CardContent>
          <dl className="grid grid-cols-2 gap-x-6 gap-y-3 md:flex md:flex-wrap md:gap-x-10">
            {facts.map((fact) => (
              <div key={fact.label} className="min-w-0">
                <dt className="text-sm text-muted-foreground">{fact.label}</dt>
                <dd className="font-medium break-words">{fact.value}</dd>
              </div>
            ))}
          </dl>
        </CardContent>
      </Card>
      <UserForm user={user} roleOptions={roleOptions} readOnly={!canWrite} />
    </>
  );
}
