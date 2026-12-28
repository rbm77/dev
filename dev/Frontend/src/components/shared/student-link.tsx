import Link from "next/link";
import { can } from "@/lib/permissions";
import { verifySession } from "@/lib/session";

/** Student name, linked to its page when the user can open it. */
export async function StudentLink({ id, name }: { id: number; name: string | undefined }) {
  const session = await verifySession();
  const label = name ?? `Estudiante #${id}`;
  if (!can(session.permissions, "STUDENT", "READ")) {
    return label;
  }
  return (
    <Link href={`/students/${id}`} className="text-link underline-offset-4 hover:underline">
      {label}
    </Link>
  );
}
