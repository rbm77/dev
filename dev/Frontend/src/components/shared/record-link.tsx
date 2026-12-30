import Link from "@/components/shared/link";
import { can, type Resource } from "@/lib/permissions";
import { verifySession } from "@/lib/session";

type RecordLinkProps = { resource: Resource; href: string; children: React.ReactNode };

/** Text linked to the page of another record when the user can open it; plain text otherwise. */
export async function RecordLink({ resource, href, children }: RecordLinkProps) {
  const session = await verifySession();
  if (!can(session.permissions, resource, "READ")) {
    return children;
  }
  return (
    <Link href={href} className="text-link underline-offset-4 hover:underline">
      {children}
    </Link>
  );
}
