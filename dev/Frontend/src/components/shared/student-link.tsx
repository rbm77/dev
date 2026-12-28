import { RecordLink } from "./record-link";

/** Student name, linked to its page when the user can open it. */
export function StudentLink({ id, name }: { id: number; name: string | undefined }) {
  return (
    <RecordLink resource="STUDENT" href={`/students/${id}`}>
      {name ?? `Estudiante #${id}`}
    </RecordLink>
  );
}
